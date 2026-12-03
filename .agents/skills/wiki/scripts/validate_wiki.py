#!/usr/bin/env python3
# /// script
# dependencies = ["pyyaml"]
# ///
"""Validate an OKF v0.2 wiki bundle."""

from __future__ import annotations

import argparse
from datetime import date
from pathlib import Path
import re
import sys

try:
    import yaml
except ImportError:
    print("validate_wiki.py requires PyYAML; run it with uv", file=sys.stderr)
    raise SystemExit(2)


FRONTMATTER = re.compile(r"\A---\r?\n(?P<body>.*?)(?:\r?\n)---(?:\r?\n|\Z)", re.DOTALL)
DATE_HEADING = re.compile(r"^## (\d{4}-\d{2}-\d{2})\s*$")
RESERVED = {"index.md", "log.md"}


def parse_frontmatter(path: Path, text: str) -> tuple[dict | None, str | None]:
    match = FRONTMATTER.match(text)
    if not match:
        return None, None
    try:
        metadata = yaml.safe_load(match.group("body"))
    except yaml.YAMLError as error:
        return None, f"{path}: invalid YAML frontmatter: {error}"
    if not isinstance(metadata, dict):
        return None, f"{path}: frontmatter must be a YAML mapping"
    return metadata, None


def validate_log(path: Path, text: str, errors: list[str]) -> None:
    if FRONTMATTER.match(text):
        errors.append(f"{path}: log.md must not have frontmatter")

    dates: list[date] = []
    for line in text.splitlines():
        if not line.startswith("## "):
            continue
        match = DATE_HEADING.match(line)
        if not match:
            errors.append(f"{path}: log date heading must use ## YYYY-MM-DD: {line}")
            continue
        try:
            dates.append(date.fromisoformat(match.group(1)))
        except ValueError:
            errors.append(f"{path}: invalid log date: {match.group(1)}")
    if dates != sorted(dates, reverse=True):
        errors.append(f"{path}: log date headings must be newest first")


def validate_index(path: Path, text: str, is_root: bool, errors: list[str]) -> None:
    metadata, error = parse_frontmatter(path, text)
    if error:
        errors.append(error)
    if metadata is not None:
        if not is_root:
            errors.append(f"{path}: only bundle-root index.md may have frontmatter")
        elif metadata != {"okf_version": "0.2"}:
            errors.append(f"{path}: root index frontmatter must only declare okf_version: \"0.2\"")


def validate_bundle(root: Path) -> list[str]:
    errors: list[str] = []
    if not root.is_dir():
        return [f"not a directory: {root}"]

    for path in sorted(root.rglob("*.md")):
        relative = path.relative_to(root)
        if path.name == "log.md":
            validate_log(path, path.read_text(encoding="utf-8"), errors)
            continue
        if path.name == "index.md":
            validate_index(
                path,
                path.read_text(encoding="utf-8"),
                relative == Path("index.md"),
                errors,
            )
            continue

        metadata, error = parse_frontmatter(path, path.read_text(encoding="utf-8"))
        if error:
            errors.append(error)
        elif metadata is None:
            errors.append(f"{path}: concept must have YAML frontmatter")
        elif not isinstance(metadata.get("type"), str) or not metadata["type"].strip():
            errors.append(f"{path}: frontmatter must have a non-empty string type")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    args = parser.parse_args()
    errors = validate_bundle(args.directory)
    if errors:
        print("OKF validation failed:", file=sys.stderr)
        print("\n".join(f"- {error}" for error in errors), file=sys.stderr)
        return 1
    print(f"OKF v0.2 validation passed: {args.directory}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
