#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
run() { /usr/bin/time -p "$@"; }

: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL.}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to an evidence directory outside the project.}"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the installed web runtime.}"
[[ "$CAPTURE_URL" =~ ^https?://[^[:space:]]+$ ]] || { echo 'CAPTURE_URL must be an HTTP(S) URL.' >&2; exit 1; }
run mkdir -p "$CAPTURE_DIR"
CAPTURE_DIR="$(run readlink -f "$CAPTURE_DIR")"
case "$CAPTURE_DIR" in
  "$PROJECT_DIR"|"$PROJECT_DIR"/*) echo 'CAPTURE_DIR must be outside the source project.' >&2; exit 1 ;;
esac
[[ -f "$RUNTIME_DIR/scripts/default-capture.mjs" ]] || { echo 'Browser capture runtime is unavailable.' >&2; exit 1; }
# The runtime opens the exact URL in its own Chromium instance, waits for load/render readiness,
# saves desktop and mobile PNGs, and closes that browser before returning.
run env CAPTURE_STRICT=1 CAPTURE_URL="$CAPTURE_URL" CAPTURE_DIR="$CAPTURE_DIR" node "$RUNTIME_DIR/scripts/default-capture.mjs"
run test -s "$CAPTURE_DIR/final-desktop.png"
run test -s "$CAPTURE_DIR/final-mobile.png"
