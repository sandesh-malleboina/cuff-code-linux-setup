#!/usr/bin/env bash
# Send the Cuff Code pairing link to the watch over ADB (the "Pair with adb instead" route in docs/SETUP.md).
# The bridge token is read from ~/.cuffcode/token and never printed. The watch then shows
# "Pair with host:port?" and the first 12 characters of the key; it saves nothing until Pair is tapped.
set -u
ADB="${ADB:-$HOME/android-platform-tools/platform-tools/adb}"
APP="$HOME/cuff-code/app/cuff-code-bridge-2.4.0"
STATE="${CUFF_STATE_DIR:-$HOME/.cuffcode}"
HOST="${1:-192.168.0.13}"
PORT="${2:-8477}"

S="$("$ADB" devices -l | awk '$2=="device" && /model:SM_R895F/{print $1; exit}')"
[ -n "$S" ] || { echo "Watch not connected over ADB." >&2; exit 2; }
[ -r "$STATE/token" ] || { echo "No bridge token yet: start the bridge first." >&2; exit 3; }

PIN="$(node "$APP/bridge/tls-cert.js" --pin "$STATE" | tr -d '\r\n')"
[ -n "$PIN" ] || { echo "Could not work out the bridge key pin." >&2; exit 4; }
TOKEN="$(tr -d '\r\n' < "$STATE/token")"

LINK="cuffcode://pair?url=https%3A%2F%2F${HOST}%3A${PORT}&token=${TOKEN}&pin=${PIN}"
"$ADB" -s "$S" shell input keyevent KEYCODE_WAKEUP >/dev/null 2>&1
"$ADB" -s "$S" shell am start -n dev.cuffcode/.MainActivity --es link "'$LINK'" >/dev/null 2>&1 \
  && echo "Pairing link sent to the watch for https://${HOST}:${PORT} (key starts ${PIN:0:12})."
