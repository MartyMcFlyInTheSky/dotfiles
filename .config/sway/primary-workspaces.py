import json
import subprocess
import sys
from collections.abc import Iterable

LAPTOP = "eDP-1"


class SwayCommandError(RuntimeError):
    pass


def sway(*args: str) -> list[dict]:
    return json.loads(subprocess.check_output(["swaymsg", "-r", *args], text=True, timeout=3))


def run_commands(commands: list[str]) -> None:
    if commands:
        try:
            results = sway("; ".join(commands))
        except subprocess.CalledProcessError as error:
            raise SwayCommandError(error.output.strip()) from error
        if failures := [result["error"] for result in results if not result["success"]]:
            raise SwayCommandError("; ".join(failures))


def place_workspaces(primary: str) -> None:
    workspaces = sway("-t", "get_workspaces")
    misplaced = [
        workspace for workspace in workspaces
        if 1 <= workspace["num"] <= 10 and workspace["output"] != primary
    ]
    if not misplaced:
        return

    # Sway's workspace move focuses the moved workspace. Keep the original focus
    # and move that workspace last so an empty focused workspace survives the move.
    misplaced.sort(key=lambda workspace: workspace["focused"])
    commands = []
    for workspace in misplaced:
        name = json.dumps(workspace["name"], ensure_ascii=False)
        commands.extend([
            f"workspace --no-auto-back-and-forth {name}",
            f"move workspace to output {json.dumps(primary)}",
        ])
    focused = next((workspace for workspace in workspaces if workspace["focused"]), None)
    if focused and not misplaced[-1]["focused"]:
        commands.append(
            f"workspace --no-auto-back-and-forth {json.dumps(focused['name'], ensure_ascii=False)}"
        )
    run_commands(commands)


def watch(events: Iterable[dict]) -> None:
    active_outputs: set[str] = set()
    spare_outputs: set[str] = set()
    primary = None
    for event in events:
        change = event.get("change")
        initial = event.get("first") is True
        if initial or change in {"unspecified", "reload"}:
            outputs = [output["name"] for output in sway("-t", "get_outputs") if output["active"]]
            external = [name for name in outputs if name != LAPTOP]
            added = [name for name in external if name not in active_outputs]
            if added or primary not in external:
                primary = next(iter(added or external or outputs), None)
            if change == "reload":
                spare_outputs.clear()
            # If its last workspace moves, a secondary output needs a spare
            # outside 1–10 rather than another numbered workspace to route.
            new_spares = [name for name in outputs if name != primary and name not in spare_outputs]
            run_commands([
                f'workspace "spare-{name}" output {json.dumps(name)}' for name in new_spares
            ])
            spare_outputs.update(new_spares)
            active_outputs = set(outputs)
        if primary and (initial or change in {"unspecified", "reload", "init", "rename"}):
            try:
                place_workspaces(primary)
            except SwayCommandError as error:
                # The next event reconciles a workspace or output that changed
                # between the snapshot and the move.
                print(f"primary-workspaces: {error}", file=sys.stderr)


def main() -> None:
    # Subscription sends an initial tick before subsequent changes.
    with subprocess.Popen(
        ["swaymsg", "-r", "-m", "-t", "subscribe", '["output","workspace","tick"]'],
        stdout=subprocess.PIPE,
        text=True,
    ) as subscription:
        try:
            watch(map(json.loads, subscription.stdout))
            if subscription.wait():
                raise SwayCommandError("Could not subscribe to Sway events")
        finally:
            if subscription.poll() is None:
                subscription.terminate()


if __name__ == "__main__":
    try:
        main()
    except (OSError, subprocess.SubprocessError, SwayCommandError, ValueError) as error:
        print(f"primary-workspaces: {error}", file=sys.stderr)
        sys.exit(1)
