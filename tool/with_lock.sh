#!/usr/bin/env bash
# Runs a command while holding a named lock, so that tools which cannot run
# twice at once in one checkout (build_runner, gen-l10n, git commit) queue up
# instead of colliding.
#
#   tool/with_lock.sh codegen dart run build_runner build -d
#   tool/with_lock.sh git git commit -m "..." -- path/a path/b
#
# The lock is a directory under .dart_tool/locks; a lock older than 15 minutes
# is treated as abandoned and taken over.
set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "usage: tool/with_lock.sh <lock-name> <command> [args...]" >&2
  exit 64
fi

root="$(cd "$(dirname "$0")/.." && pwd)"
name="$1"
shift

lock_root="$root/.dart_tool/locks"
lock="$lock_root/$name.lock"
mkdir -p "$lock_root"

waited=0
until mkdir "$lock" 2>/dev/null; do
  if [ -d "$lock" ]; then
    age=$(( $(date +%s) - $(stat -f %m "$lock" 2>/dev/null || stat -c %Y "$lock") ))
    if [ "$age" -gt 900 ]; then
      rmdir "$lock" 2>/dev/null || true
      continue
    fi
  fi
  sleep 2
  waited=$((waited + 2))
  if [ "$waited" -ge 1200 ]; then
    echo "with_lock: gave up waiting for the '$name' lock" >&2
    exit 75
  fi
done
trap 'rmdir "$lock" 2>/dev/null || true' EXIT

"$@"
