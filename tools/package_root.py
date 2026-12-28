#!/usr/bin/env python3
"""Print a local package root from the current Dart Pub resolution."""
import argparse
import json
from pathlib import Path
from urllib.parse import unquote, urljoin, urlsplit


def package_root(config, name):
    config = config.resolve(strict=True)
    packages = json.loads(config.read_text(encoding='utf-8'))['packages']
    for package in packages:
        if package['name'] != name:
            continue
        uri = urlsplit(urljoin(config.as_uri(), package['rootUri']))
        if uri.scheme != 'file' or uri.netloc or uri.query or uri.fragment:
            raise ValueError(f'{name} must resolve to a local package directory')
        return Path(unquote(uri.path)).resolve(strict=True)
    raise ValueError(f'{name} is missing from {config}')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('name')
    parser.add_argument('--config', type=Path, default=Path('.dart_tool/package_config.json'))
    args = parser.parse_args()
    try:
        print(package_root(args.config, args.name))
    except (OSError, ValueError) as error:
        parser.exit(1, f'{error}\n')
