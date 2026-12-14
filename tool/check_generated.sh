#!/usr/bin/env bash
# Fails if committed generated code is stale (guide step 27).
# Regenerates build_runner outputs (riverpod, freezed, json) and
# localizations, then checks that nothing changed.
set -euo pipefail
cd "$(dirname "$0")/.."

dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n

if ! git diff --exit-code --stat -- lib; then
  echo
  echo "Generated code is out of date. Run tool/check_generated.sh locally"
  echo "and commit the regenerated files."
  exit 1
fi
echo "Generated code is up to date."
