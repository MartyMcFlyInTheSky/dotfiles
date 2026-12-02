import json
import os
import socket
import subprocess
from pathlib import Path
from urllib.parse import unquote, urlsplit


def focused_pid(node: dict) -> int | None:
    if node["focused"]:
        return node.get("pid")
    for child in node["nodes"] + node["floating_nodes"]:
        pid = focused_pid(child)
        if pid is not None:
            return pid
    return None


def read_json(command: list[str], *, env: dict[str, str] | None = None):
    return json.loads(subprocess.check_output(command, text=True, timeout=2, env=env))


def local_pane_directory(uri: str) -> Path | None:
    cwd = urlsplit(uri)
    # Remote panes may report directories that also happen to exist locally.
    if cwd.scheme != "file" or cwd.netloc.lower() not in {"", "localhost", socket.gethostname().lower()}:
        return None
    directory = Path(unquote(cwd.path))
    return directory if directory.is_absolute() and directory.is_dir() else None


def focused_pane_directory() -> Path | None:
    pid = focused_pid(read_json(["swaymsg", "-t", "get_tree"]))
    runtime_dir = os.environ.get("XDG_RUNTIME_DIR")
    if pid is None or not runtime_dir:
        return None

    # Target the focused GUI's socket rather than WezTerm's default instance.
    gui_socket = Path(runtime_dir) / "wezterm" / f"gui-sock-{pid}"
    if not gui_socket.is_socket():
        return None
    cli = ["wezterm", "cli", "--no-auto-start"]
    env = dict(os.environ, WEZTERM_UNIX_SOCKET=str(gui_socket))
    clients = read_json([*cli, "list-clients", "--format", "json"], env=env)
    pane_id = next((client.get("focused_pane_id") for client in clients if client["pid"] == pid), None)
    if pane_id is None:
        return None
    panes = read_json([*cli, "list", "--format", "json"], env=env)
    uri = next((pane.get("cwd") for pane in panes if pane["pane_id"] == pane_id), None)
    return local_pane_directory(uri) if uri else None


def main() -> None:
    try:
        directory = focused_pane_directory()
    except (OSError, subprocess.SubprocessError, ValueError):
        # Focus or the mux connection can disappear before the shortcut finishes.
        directory = None
    os.execvp("wezterm", ["wezterm", "start", "--cwd", str(directory or Path.home())])


if __name__ == "__main__":
    main()
