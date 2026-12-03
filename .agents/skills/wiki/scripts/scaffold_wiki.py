#!/usr/bin/env python3
"""Create an empty OKF v0.2 wiki bundle."""

from __future__ import annotations

import argparse
from datetime import datetime, timezone
from pathlib import Path
import sys


INDEX = '''---
okf_version: "0.2"
---

# Wiki
'''

LOG = '''# Directory Update Log

## {date}
* **Initialization**: Created OKF v0.2 wiki scaffold.
'''


def create_scaffold(root: Path) -> None:
    if root.exists() and any(root.iterdir()):
        raise FileExistsError(f"refusing non-empty directory: {root}")

    root.mkdir(parents=True, exist_ok=True)
    (root / "index.md").write_text(INDEX, encoding="utf-8")
    (root / "log.md").write_text(
        LOG.format(date=datetime.now(timezone.utc).date().isoformat()),
        encoding="utf-8",
    )
    (root / "concepts").mkdir()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    args = parser.parse_args()

    try:
        create_scaffold(args.directory)
    except FileExistsError as error:
        print(error, file=sys.stderr)
        return 2

    print(f"created OKF v0.2 wiki scaffold: {args.directory}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
