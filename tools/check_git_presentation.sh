#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD
resolved_ui=$(python3 tools/package_root.py busystack_git_flutter)
python3 tools/prepare_git_test_support.py
python3 -B "$resolved_ui/tool/test_consumer_consistency.py"
python3 -B "$resolved_ui/tool/check_consumer_consistency.py" --consumer "$root"

# The shared analyzer audit needs the package's standalone development
# dependencies. Resolve those in a private copy of the released sources.
verification_root=$(mktemp -d)
trap 'rm -rf -- "$verification_root"' EXIT
ui="$verification_root/busystack_git_flutter"
mkdir "$ui"
cp -a "$resolved_ui"/. "$ui"
(
  cd "$ui"
  flutter pub get --enforce-lockfile
  dart run tool/test_native_presentation_audit.dart
  dart run tool/check_native_presentation.dart lib/src "$root/lib/src/git" \
    --host-source "$root/lib/src/git/application/shared_git_presentation.dart" \
    --host-root BusyMarkGitPresentation --host-root BusyMarkGitDialogShell
  if [[ ${1:-} == --shared-suite ]]; then
    flutter test --no-pub
    cmake -S linux/native -B "$verification_root/git-accessibility" -G Ninja
    cmake --build "$verification_root/git-accessibility"
    dbus-run-session -- xvfb-run -a ctest --test-dir "$verification_root/git-accessibility" --output-on-failure
  fi
)
(
  cd tools/git_ui_audit
  dart pub get --enforce-lockfile
  dart run bin/check.dart --self-test
  dart run bin/check.dart
  dart run bin/check_design_boundary.dart --self-test
  dart run bin/check_design_boundary.dart
  dart run bin/check_sidebar.dart --self-test
  dart run bin/check_sidebar.dart
)

# Resolved source compliance is paired with actual host geometry/state checks.
flutter test --no-pub test/src/git/actions_native_contract_test.dart test/src/git/log_layout_correction_test.dart test/src/git/native_presentation_contract_test.dart test/src/git/log_comparison_native_test.dart test/src/git/git_navigation_visual_contract_test.dart test/src/git/git_navigation_golden_test.dart test/src/sidebar_native_contract_test.dart
