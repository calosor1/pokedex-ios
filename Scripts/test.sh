#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"

if [[ -z "${SIMULATOR_ID:-}" ]]; then
    sdk_version=$(xcrun --sdk iphonesimulator --show-sdk-version)
    sdk_major=${sdk_version%%.*}
    SIMULATOR_ID=$(xcrun simctl list devices available --json | python3 -c '
import json, sys
major = sys.argv[1]
devices = json.load(sys.stdin)["devices"]
phones = [device for runtime, rows in sorted(devices.items(), reverse=True)
          if "iOS-" + major + "-" in runtime for device in rows if "iPhone" in device["name"]]
if not phones:
    sys.exit("No compatible iPhone simulator found. Install an iOS runtime in Xcode Settings.")
print(next((device["udid"] for device in phones if device["state"] == "Booted"), phones[0]["udid"]))
' "$sdk_major")
fi

xcodebuild test \
    -project Pokedex.xcodeproj \
    -scheme Pokedex \
    -destination "platform=iOS Simulator,id=$SIMULATOR_ID" \
    -derivedDataPath "${DERIVED_DATA_PATH:-/tmp/pokedex-ios-build}" \
    CODE_SIGNING_ALLOWED=NO "$@"
