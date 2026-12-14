#!/usr/bin/env bash
# Checks formatting of hand-written Dart only (generated code is excluded).
set -euo pipefail
cd "$(dirname "$0")/.."
git ls-files -z '*.dart' \
  | grep -zvE '\.g\.dart$|\.freezed\.dart$|lib/l10n/app_localizations|firebase_options\.dart$' \
  | xargs -0 dart format --output=none --set-exit-if-changed
