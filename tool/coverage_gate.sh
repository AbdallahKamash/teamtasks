#!/usr/bin/env bash
# Fails when line coverage of hand-written code is below a minimum (step 30).
# Usage: tool/coverage_gate.sh [min_percent] [lcov_file]
set -euo pipefail
MIN="${1:-85}"
LCOV="${2:-coverage/lcov.info}"

awk -v min="$MIN" -F: '
  /^SF:/ { skip = ($2 ~ /\.g\.dart$|\.freezed\.dart$|app_localizations|firebase_options\.dart$/) }
  /^LF:/ && !skip { found += $2 }
  /^LH:/ && !skip { hit += $2 }
  END {
    if (found == 0) { print "No coverage data found."; exit 1 }
    pct = 100 * hit / found
    printf "Line coverage (hand-written code): %.1f%% (%d/%d), minimum %s%%\n", pct, hit, found, min
    if (pct < min) exit 1
  }
' "$LCOV"
