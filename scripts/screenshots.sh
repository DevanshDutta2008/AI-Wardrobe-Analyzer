#!/bin/bash
# Starts the app in an iPhone simulator and takes a picture of each tab.
# Runs on GitHub's Mac, not on Windows.
set -euo pipefail

app="$1"
out="$2"
mkdir -p "$out"

# Use the newest available iPhone simulator.
phone=$(xcrun simctl list devices available --json | python3 -c '
import json, re, sys
found = []
for runtime, devices in json.load(sys.stdin)["devices"].items():
    match = re.search(r"iOS-(\d+)-(\d+)", runtime)
    if not match:
        continue
    for device in devices:
        if device["name"].startswith("iPhone"):
            plain = re.fullmatch(r"iPhone \d+", device["name"]) is not None
            found.append((int(match[1]), int(match[2]), plain, device["name"], device["udid"]))
if not found:
    sys.exit("No iPhone simulator found")
print(max(found)[4])
')

xcrun simctl boot "$phone"
xcrun simctl bootstatus "$phone" -b
xcrun simctl status_bar "$phone" override --time "9:41" --batteryState charged --batteryLevel 100
xcrun simctl install "$phone" "$app"

shoot() {
  xcrun simctl ui "$phone" appearance "$1"
  xcrun simctl launch --terminate-running-process "$phone" com.devanshdutta.almirah \
    -sampleClothes YES -tab "$2"
  sleep 6
  # A crashed app would leave a picture of the home screen, so check that it's still running.
  local running
  running=$(xcrun simctl spawn "$phone" launchctl list)
  if [[ "$running" != *com.devanshdutta.almirah* ]]; then
    echo "The app crashed on the $2 tab"
    exit 1
  fi
  xcrun simctl io "$phone" screenshot "$out/$2-$1.png"
}

for look in light dark; do
  for tab in today clothes laundry; do
    shoot "$look" "$tab"
  done
done
