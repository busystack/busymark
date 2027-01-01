"""Verify the effective Snap recipe and metadata extracted from its artifact."""

import argparse
from pathlib import Path, PurePosixPath

import yaml

from snap_graphics_payload import EXCLUDED_PACKAGES as EXCLUDED_GRAPHICS_PACKAGES
from snap_graphics_payload import EXCLUDED_PATHS as EXCLUDED_GRAPHICS_PATHS
from snap_media_payload import excluded_package, excluded_path


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("expanded", type=Path)
    parser.add_argument("metadata", type=Path)
    parser.add_argument("package_listing", type=Path)
    parser.add_argument("manifest", type=Path)
    args = parser.parse_args()
    expanded, metadata = [
        yaml.safe_load(path.read_text(encoding="utf-8"))
        for path in (args.expanded, args.metadata)
    ]
    for document in (expanded, metadata):
        require(document["name"] == "busymark", "Expected the shipping BusyMark snap")
        require(document["base"] == "core26", "Expected the core26 base")
        require(document["confinement"] == "strict", "Expected strict confinement")
        app = document["apps"]["busymark"]
        require(app["command"] == "bin/busymark-launch",
                "Expected the BusyMark launcher")
        require(app["environment"]["GDK_BACKEND"] == "x11,wayland",
                "Expected X11 before Wayland in the GTK backend preference")
        require({"audio-playback", "gsettings"}.issubset(app["plugs"]),
                "Missing playback or GSettings interface")
        require(app["command-chain"] == [
            "snap/command-chain/gpu-2604-wrapper", "snap/command-chain/desktop-launch",
        ], "Unexpected desktop launch chain")
        for plug, provider in (("gnome-core26", "gnome-core26"), ("gpu-2604", "mesa-2604")):
            configuration = document["plugs"][plug]
            require(configuration["interface"] == "content"
                    and configuration["default-provider"] == provider,
                    f"Unexpected provider of the {plug} content plug")
    listing = args.package_listing.read_text(encoding="utf-8").splitlines()
    wrapper_entries = [
        line.split() for line in listing
        if line.split() and line.split()[-1] == "squashfs-root/bin/busymark-launch"
    ]
    require(len(wrapper_entries) == 1
            and len(wrapper_entries[0][0]) == 10
            and wrapper_entries[0][0][0] == "-"
            and "x" in wrapper_entries[0][0][1:],
            "The packed bin/busymark-launch wrapper is missing or not executable")
    runtime = PurePosixPath("libexec/git-runtime")
    paths = {}
    for line in listing:
        mode = line.split(maxsplit=1)[0] if line.strip() else ""
        _, separator, relative = line.partition(" squashfs-root/")
        if separator:
            paths[PurePosixPath(relative.partition(" -> ")[0])] = mode
    require("x" in paths.get(runtime / "bin/git", ""),
            "Packed Snap is missing the controlled Git executable")
    require(paths.get(PurePosixPath(
        "libexec/busymark/piper/onnxruntime/capi/libonnxruntime.so.1.32.0"
    ), "").startswith("-"), "Packed Snap is missing Piper's ONNX Runtime 1.32.0")
    manifest = yaml.safe_load(args.manifest.read_text(encoding="utf-8"))
    for record in manifest["primed-stage-packages"]:
        package = record.split("=", 1)[0].split(":", 1)[0]
        require(not excluded_package(package), f"Inference package was primed: {record}")
        require(package not in EXCLUDED_GRAPHICS_PACKAGES,
                f"Unused Ubuntu graphics dependency was primed: {record}")
    for path, mode in paths.items():
        require(not excluded_path(path), f"Packed Snap contains an inference component: {path}")
        require(not any(path.is_relative_to(excluded) for excluded in EXCLUDED_GRAPHICS_PATHS),
                f"Packed Snap contains an unused Ubuntu graphics dependency: {path}")
        if path.is_relative_to(runtime):
            continue
        is_tool = mode.startswith("l") or (mode.startswith("-") and "x" in mode)
        require(path.name != "git-core" and not (is_tool and (
            path.name in ("git", "scalar") or path.name.startswith("git-"))),
            f"Packed Snap contains a second Git distribution: {path}")
    require(expanded["version"] == metadata["version"], "Snap version differs from recipe")
    require(expanded["platforms"] == {"amd64": {"build-on": ["amd64"], "build-for": ["amd64"]}},
            "Unexpected build platform")
    require(expanded["layout"]["/usr/libexec/glycin-loaders"]["bind"] ==
            "$SNAP/gnome-platform/usr/libexec/glycin-loaders", "Missing Glycin loader layout")
    require("gnome-core26-sdk" in expanded["parts"]["gnome/sdk"]["build-snaps"],
            "Expected the core26 GNOME build SDK")
    require("gnome-core26-sdk" in expanded["parts"]["gnome/cleanup"]["override-prime"],
            "Missing GNOME library cleanup")
    require("mesa-2604" in expanded["parts"]["gnome/gpu/cleanup"]["override-prime"],
            "Missing graphics library cleanup")


if __name__ == "__main__":
    main()
