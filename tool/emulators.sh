#!/usr/bin/env bash
# Starts the Firebase Auth + Firestore emulators with the committed demo data
# (guide step 51). Data changes are saved back to emulator-seed/ on exit.
#
#   tool/emulators.sh          start with the seed
#   tool/emulators.sh --seed   rebuild emulator-seed/ from tool/seed/seed.mjs
set -euo pipefail
cd "$(dirname "$0")/.."
PROJECT=team-tasks-203

if [[ "${1:-}" == "--seed" ]]; then
  (cd tool/seed && npm install --no-audit --no-fund --silent)
  rm -rf emulator-seed
  firebase emulators:exec --project "$PROJECT" --only auth,firestore \
    --export-on-exit emulator-seed "node tool/seed/seed.mjs"
  exit 0
fi

firebase emulators:start --project "$PROJECT" --only auth,firestore \
  --import emulator-seed --export-on-exit emulator-seed
