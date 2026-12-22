#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
build_dir="${DERIVED_DATA_PATH:-/tmp/pokedex-ios-build}"
wait_seconds="${SCREENSHOT_WAIT_SECONDS:-10}"
device="${SIMULATOR_ID:-booted}"
mkdir -p "$build_dir" docs/screenshots
xcodebuild build -project Pokedex.xcodeproj -scheme Pokedex -sdk iphonesimulator \
    -configuration Debug -derivedDataPath "$build_dir" CODE_SIGNING_ALLOWED=NO \
    > "$build_dir/screenshot-build.log" 2>&1
xcrun simctl install "$device" "$build_dir/Build/Products/Debug-iphonesimulator/Pokedex.app"

capture() {
    local name="$1"
    shift
    xcrun simctl launch --terminate-running-process "$device" com.calosor1.pokedex "$@"
    sleep "$wait_seconds"
    xcrun simctl io "$device" screenshot "docs/screenshots/$name.png"
}

capture login
capture catalog --screen catalog
capture filters --screen filters
capture details --screen details --pokemon-id 54
capture statistics --screen statistics --pokemon-id 54
capture evolutions --screen evolutions --pokemon-id 54
capture scanner-empty --screen scanner-empty
capture scanner --screen scanner --qr-url https://mapi.cegeplabs.qc.ca/pokedex/v2/pokemons/charmander
