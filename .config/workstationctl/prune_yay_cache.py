#!/usr/bin/env python3
"""Keep three generations of yay's .pkg.tar.zst, source archives and .deb files."""

from __future__ import annotations

import argparse
import os
import re
import stat
import subprocess
import sys
from collections import defaultdict
from functools import cache, cmp_to_key
from pathlib import Path

ARCHIVE = r"tar(?:\.(?:zst|gz|xz|bz2|lz4|lrz|lzo|Z))?"
PACKAGE = re.compile(
    rf"(?P<name>.+)-(?P<version>[^\s-]+)-(?P<release>[0-9.]+)"
    rf"-(?P<arch>[\w]+)\.pkg\.{ARCHIVE}"
)
SOURCE = re.compile(
    rf"(?:(?P<name>.+?)[_-])?v?(?P<version>[0-9]+(?:\.[0-9A-Za-z]+)+)"
    rf"(?:[-_](?P<arch>x86_64|amd64|aarch64|arm64|armv7h|i[3-6]86|riscv64))?"
    rf"\.(?P<format>{ARCHIVE})"
)
DEB = re.compile(
    r"(?P<name>.+?)[_-]v?(?P<version>[0-9]+(?:\.[0-9A-Za-z]+)+"
    r"(?:-[0-9A-Za-z.+~]+)?)(?:_(?P<arch>[\w-]+))?\.deb"
)


def identify(filename: str) -> tuple[tuple[str, str, str], str] | None:
    """Return the artifact group and version for a recognized cache filename."""
    if match := PACKAGE.fullmatch(filename):
        version = f"{match['version']}-{match['release']}"
        return ("package", match["name"], match["arch"]), version
    if match := DEB.fullmatch(filename):
        return ("deb", match["name"], match["arch"] or ""), match["version"]
    if ".pkg.tar" not in filename and (match := SOURCE.fullmatch(filename)):
        variant = f"{match['arch'] or ''}.{match['format']}"
        return ("source", match["name"] or "", variant), match["version"]
    return None


@cache
def compare_versions(first: str, second: str) -> int:
    return int(subprocess.check_output(["vercmp", first, second], text=True))


def candidates(root: Path) -> list[tuple[Path, os.stat_result]]:
    """Scan artifact files directly inside each yay package directory."""
    outdated = []
    for directory in sorted(root.iterdir()):
        if directory.is_symlink() or not directory.is_dir():
            continue
        groups = defaultdict(lambda: defaultdict(list))
        for path in sorted(directory.iterdir()):
            artifact = identify(path.name)
            if artifact is None:
                continue
            info = path.lstat()
            if stat.S_ISREG(info.st_mode):
                group, version = artifact
                groups[group][version].append((path, info))
        for versions in groups.values():
            ordered = sorted(versions, key=cmp_to_key(compare_versions), reverse=True)
            previous = None
            generations = 0
            for version in ordered:
                if previous is None or compare_versions(version, previous) != 0:
                    generations += 1
                if generations > 3:
                    outdated.extend(versions[version])
                previous = version
    return outdated


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    cache_home = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache")
    parser.add_argument("--cache-dir", type=Path, default=cache_home / "yay")
    parser.add_argument("--apply", action="store_true", help="delete listed artifacts")
    args = parser.parse_args()
    try:
        root = args.cache_dir.expanduser().resolve(strict=True)
        outdated = candidates(root)
        for path, info in outdated:
            if args.apply:
                if path.parent.is_symlink() or path.lstat() != info:
                    raise OSError(f"cache entry changed during cleanup: {path}")
                path.unlink()
            print(f"{'Deleted' if args.apply else 'Would delete'}: {path}")
    except (OSError, subprocess.CalledProcessError) as error:
        print(f"prune-yay-cache: {error}", file=sys.stderr)
        return 1
    size = sum(info.st_size for _, info in outdated)
    print(f"{len(outdated)} files, {size / 1024**2:.1f} MiB")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
