#!/usr/bin/env bash
set -euo pipefail

root=${1:?Pass the bundle or mounted Snap root}
runtime="$root/libexec/git-runtime"
for executable in bin/git libexec/git-core/git-remote-https libexec/git-core/git-credential-libsecret; do
  test -x "$runtime/$executable" || {
    echo "Missing Git runtime executable: $runtime/$executable" >&2
    exit 1
  }
done
test -x "$root/libexec/busymark/busystack-git-helper"
test -d "$runtime/share/git-core/templates"

duplicates=$(find "$root" -path "$runtime" -prune -o \
  \( -type d -name git-core -o \
     \( -type l -o -type f -perm /111 \) \
       \( -name git -o -name 'git-*' -o -name scalar \) \) -print)
if [[ -n "$duplicates" ]]; then
  printf 'Unexpected Git distribution files:\n%s\n' "$duplicates" >&2
  exit 1
fi
