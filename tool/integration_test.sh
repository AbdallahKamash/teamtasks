#!/usr/bin/env bash
# Runs the end-to-end test on one device against the local Firebase emulators.
#
#   tool/emulators.sh                       # in another terminal, leave running
#   flutter devices                         # shows the ids
#   tool/integration_test.sh emulator-5554  # an Android emulator
#   tool/integration_test.sh <simulator-udid>
#
# It starts neither the emulators nor the device. Physical devices are refused:
# there, "localhost" is the device itself. The test accounts are read from
# tool/seed/seed.mjs at run time, so they are written down in one place only.
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ $# -ne 1 ]]; then
  echo "usage: tool/integration_test.sh <device-id>   (see: flutter devices)" >&2
  exit 64
fi
device="$1"
simulators="$(xcrun simctl list devices 2>/dev/null || true)"

if [[ "$device" == emulator-* ]]; then
  # The computer this runs on, as an Android emulator sees it.
  emulator_host=10.0.2.2
elif [[ "$simulators" == *"($device)"* ]]; then
  emulator_host=localhost
else
  echo "'$device' is neither an Android emulator nor an iOS simulator." >&2
  exit 64
fi

for service in auth:9099 firestore:8080; do
  port="${service#*:}"
  if ! curl --silent --output /dev/null --max-time 3 "http://127.0.0.1:$port/"; then
    echo "The ${service%:*} emulator does not answer on port $port." >&2
    echo "Start both with tool/emulators.sh, then run this again." >&2
    exit 69
  fi
done

# Reads the file as text: importing it would run the seeding.
seeded() {
  node -e '
    const source = require("fs").readFileSync("tool/seed/seed.mjs", "utf8");
    const match = source.match(new RegExp(process.argv[1]));
    if (!match) {
      console.error(`tool/seed/seed.mjs has no ${process.argv[2]} any more.`);
      process.exit(1);
    }
    process.stdout.write(match[1]);
  ' "$1" "$2"
}
password="$(seeded "SEED_PASSWORD = '([^']+)'" 'password')"
lead="$(seeded "user\\('lead', '([^']+)'" 'lead account')"
dev="$(seeded "user\\('dev', '([^']+)'" 'developer account')"

exec flutter test integration_test/app_flow_test.dart -d "$device" \
  --dart-define=USE_EMULATORS=true \
  --dart-define=EMULATOR_HOST="$emulator_host" \
  --dart-define=IT_EMAIL_LEAD="$lead" \
  --dart-define=IT_EMAIL_DEV="$dev" \
  --dart-define=IT_PASSWORD="$password"
