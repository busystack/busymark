#!/usr/bin/env python3
"""Discard the Ubuntu LLVM 22 and Z3 closure left by Mesa cleanup."""

import argparse
from pathlib import Path, PurePosixPath
import shutil


EXCLUDED_PACKAGES = frozenset(("libllvm22", "libz3-4"))
LIBRARY_DIR = PurePosixPath("usr/lib/x86_64-linux-gnu")
EXCLUDED_PATHS = frozenset((
    LIBRARY_DIR / "libLLVM-22.so",
    LIBRARY_DIR / "libLLVM.so.22.1",
    LIBRARY_DIR / "libz3.so.4",
    PurePosixPath("usr/share/doc/libllvm22"),
    PurePosixPath("usr/share/doc/libz3-4"),
    PurePosixPath("usr/share/lintian/overrides/libllvm22"),
))


def prune(root):
    root = root.resolve(strict=True)
    for relative in sorted(EXCLUDED_PATHS):
        path = root / relative
        if path.parent.resolve() != path.parent:
            raise ValueError(f"Unexpected symlink in the staged package path: {relative}")
        if not path.is_symlink() and not path.exists():
            continue
        if not path.is_symlink() and path.is_dir():
            shutil.rmtree(path)
        else:
            path.unlink()
        print(f"Excluded {relative}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("root", type=Path)
    args = parser.parse_args()
    if not args.root.is_dir() or args.root.is_symlink():
        parser.error("Expected a local Snap staging directory")
    prune(args.root)
