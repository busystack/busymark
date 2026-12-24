#!/usr/bin/env python3
"""Expose fixtures and audit tools outside the resolved packages' lib directories."""
from pathlib import Path

from package_root import package_root


def main():
    root = Path(__file__).resolve().parents[1]
    config = root / '.dart_tool/package_config.json'
    links = config.parent / 'resolved_git'
    packages = {
        name: package_root(config, name)
        for name in ('busystack_git', 'busystack_git_flutter')
    }
    links.mkdir(exist_ok=True)
    for name, package in packages.items():
        link = links / name
        if link.is_symlink():
            link.unlink()
        link.symlink_to(package, target_is_directory=True)


if __name__ == '__main__':
    main()
