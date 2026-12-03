#!/usr/bin/env python3
# SPDX-License-Identifier: MIT

"""Validate release version metadata and matching release notes."""

from pathlib import Path
import re
import tomllib

ROOT = Path(__file__).resolve().parents[1]

SEMVER = r"(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)"


def require(condition, message):
    """Terminate with an actionable validation error."""

    if not condition:
        raise SystemExit(f"ERROR: {message}")


def main():
    """Validate the selected release."""

    # Validate the authoritative release version.

    version = (ROOT / "release/VERSION").read_text().strip()

    require(
        re.fullmatch(SEMVER, version),
        "Invalid release/VERSION",
    )

    # Verify Cargo package and lockfile consistency.

    manifest = tomllib.loads((ROOT / "Cargo.toml").read_text())
    lock = tomllib.loads((ROOT / "Cargo.lock").read_text())

    require(
        manifest["package"]["version"] == version,
        "Cargo.toml version mismatch",
    )

    local_versions = [
        package["version"]
        for package in lock["package"]
        if package["name"] == "sacntr_mgr" and "source" not in package
    ]

    require(
        local_versions == [version],
        "Cargo.lock version mismatch",
    )

    # Verify the corresponding release notes.

    notes_path = ROOT / f"docs/releases/{version}.md"

    require(
        notes_path.is_file(),
        f"Missing release notes: {notes_path.name}",
    )

    notes = notes_path.read_text()

    require(
        f"# sacntr_mgr v{version}" in notes.splitlines(),
        f"Incorrect release heading for v{version}",
    )

    # Preserve historical initial-release issue coverage.

    if version == "0.1.0":
        for issue in range(1, 14):
            require(
                re.search(rf"/issues/{issue}\)", notes),
                f"Missing initial release issue #{issue}",
            )

    print(f"Release notes and version validated: {version}")


if __name__ == "__main__":
    main()
