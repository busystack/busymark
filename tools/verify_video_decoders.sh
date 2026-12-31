#!/usr/bin/env bash
set -euo pipefail

mode="$1"
case "$mode" in
  standalone|snap) ;;
  *) echo "Specify standalone or snap" >&2; exit 2 ;;
esac

work="$(mktemp -d "$HOME/busymark-video-XXXXXXXX")"
trap 'rm -rf -- "$work"' EXIT

if [[ "$mode" == snap ]]; then
  # Keep the launcher's plugin paths and scanner. Change only the registry file
  # so an existing cache cannot hide loader failures or removed plugins.
  snap run --shell busymark -c '
    set -eu
    work="$(mktemp -d)"
    trap "rm -rf -- \"\$work\"" EXIT
    export GST_REGISTRY="$work/registry.bin"
    inspect="$SNAP/usr/bin/gst-inspect-1.0"
    "$inspect" --print-blacklist > "$work/blacklist" 2> "$work/scanner-errors"
    cat "$work/blacklist" "$work/scanner-errors"
    test -s "$GST_REGISTRY"
    grep -Fx "Total count: 0 blacklisted files" "$work/blacklist"
    if grep -i "failed to load plugin" "$work/scanner-errors"; then exit 1; fi
    for plugin in analyticsoverlay onnx tensordecoders tflite; do
      if "$inspect" --plugin "$plugin" >/dev/null 2>&1; then
        echo "Discovered an excluded GStreamer plugin: $plugin" >&2
        exit 1
      fi
    done
  '
fi

while read -r extension muxer encoder; do
  source="$work/sample.$extension"
  decoded="$work/frames"
  ffmpeg -hide_banner -loglevel error -f lavfi -i 'testsrc2=size=96x64:rate=12:duration=1' \
    -an -c:v "$encoder" -f "$muxer" "$source"
  caps='video/x-raw,format=I420,width=96,height=64'
  if [[ "$mode" == standalone ]]; then
    timeout 20s gst-launch-1.0 -q filesrc "location=$source" ! decodebin \
      ! videoconvert ! "$caps" ! filesink "location=$decoded"
  else
    timeout 20s snap run --shell busymark -c '
      set -eu
      "$SNAP/usr/bin/gst-launch-1.0" -q filesrc "location=$1" ! decodebin \
        ! videoconvert ! "$2" ! filesink "location=$3"
    ' busymark-video-decode "$source" "$caps" "$decoded"
  fi
  /usr/bin/python3 - "$decoded" "$extension" <<'PY'
from pathlib import Path
import sys

frame_size = 96 * 64 * 3 // 2
decoded = Path(sys.argv[1]).read_bytes()
extension = sys.argv[2]
assert len(decoded) == 12 * frame_size, (extension, len(decoded))
assert decoded[:frame_size] != decoded[-frame_size:], extension
print(f"{extension} decoded 12 changing I420 frames")
PY
  rm -- "$decoded"
done <<'FORMATS'
avi avi mpeg4
m4v mp4 libx264
mkv matroska libvpx-vp9
mov mov libx264
mp4 mp4 libx264
ogv ogg libtheora
webm webm libvpx
FORMATS
