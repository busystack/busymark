#!/usr/bin/env python3
"""Exclude Ubuntu's unused GStreamer inference components from BusyMark."""

import argparse
import os
from pathlib import Path, PurePosixPath
import re
import shutil


INFERENCE_PLUGINS = (
    "analyticsoverlay", "onnx", "tensordecoders", "tflite",
)
_INFERENCE_PACKAGES = re.compile(
    r"lib(?:absl[0-9.]+|cpuinfo[0-9.]+|dnnl[0-9.]+|farmhash[0-9.]+|onnx[0-9.]+(?:t64)?"
    r"|onnxruntime(?:[0-9.]+|-providers)|protobuf[0-9.]+(?:t64)?|pthreadpool[0-9.]+"
    r"|re2-[0-9.]+(?:-absl[0-9.]+)?|tensorflow-lite[0-9.]+|xnnpack[0-9.]+)"
)
_INFERENCE_LIBRARIES = re.compile(
    r"lib(?:absl_\w+|cpuinfo|dnnl|farmhash|gstanalytics-1\.0|onnx(?:_proto)?"
    r"|onnxruntime(?:_providers_\w+)?|protobuf|pthreadpool|re2|tensorflow-lite|XNNPACK)"
    r"\.so(?:\..+)?"
)
_PIPER_WHEEL = PurePosixPath("libexec/busymark/piper/onnxruntime/capi")


def excluded_package(name):
    return bool(_INFERENCE_PACKAGES.fullmatch(name))


def excluded_path(path):
    if path.parent in (
        PurePosixPath("usr/share/doc"), PurePosixPath("usr/share/lintian/overrides"),
    ):
        return excluded_package(path.name)
    if path.parent.name == "gstreamer-1.0":
        return path.name in {f"libgst{name}.so" for name in INFERENCE_PLUGINS}
    if path.parent == _PIPER_WHEEL and path.name in (
        "libonnxruntime.so.1.32.0", "libonnxruntime_providers_shared.so",
    ):
        return False
    return bool(_INFERENCE_LIBRARIES.fullmatch(path.name))


def prune(root):
    # Work on the part install tree before Snapcraft accounts for primed
    # packages, or on the copied development scaffold. Never follow symlinks.
    for directory, subdirs, files in os.walk(root):
        for name in sorted(subdirs + files):
            path = Path(directory, name)
            relative = path.relative_to(root)
            if not excluded_path(relative):
                continue
            if path.is_symlink() or name in files:
                path.unlink()
            else:
                shutil.rmtree(path)
            if name in subdirs:
                subdirs.remove(name)
            print(f"Excluded {relative}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("root", type=Path)
    args = parser.parse_args()
    if not args.root.is_dir() or args.root.is_symlink():
        parser.error("Expected a local Snap staging directory")
    prune(args.root)
