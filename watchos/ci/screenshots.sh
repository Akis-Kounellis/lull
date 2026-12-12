#!/bin/bash
# Installs the simulator build, opens each screen with the app's demo launch options and saves a screenshot.
set -u
UDID="$1"; OUT="$2"
BID=com.akiskounellis.lull.watchkitapp
APP=$(find watchos/build/Build/Products -name "Lull.app" -path "*watchsimulator*" | head -1)
mkdir -p "$OUT"
xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b
xcrun simctl status_bar "$UDID" override --time "10:09" 2>/dev/null || true
xcrun simctl install "$UDID" "$APP"
shot() {
  local name="$1"; shift
  xcrun simctl terminate "$UDID" "$BID" 2>/dev/null || true
  xcrun simctl launch "$UDID" "$BID" "$@" >/dev/null
  sleep 8
  xcrun simctl io "$UDID" screenshot "$OUT/$name.png" >/dev/null && echo "saved $name"
}
shot 00-first-launch
shot 01-last-night -demo -page 0
shot 02-stages -demo -page 1
shot 03-vitals -demo -page 2
shot 03a-heart-rate -demo -page 2 -vital heartRate
shot 03d-wrist-temperature -demo -page 2 -vital wristTemperature
shot 04-bedtime -demo -page 3
shot 04a-breathing -demo -page 3 -breathing
shot 05-routine -demo -page 4
shot 05a-set-bedtime -demo -page 4 -edit Bedtime
