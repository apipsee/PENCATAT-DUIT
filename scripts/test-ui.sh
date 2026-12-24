#!/usr/bin/env bash
set -euo pipefail

PROJECT="$PWD/CatatanDuit.xcodeproj"
APP_SCHEME="CatatanDuit"
TEST_SCHEME="CatatanDuitUITests"
APP_PATH="$PWD/build/SimulatorBuild/Build/Products/Debug-iphonesimulator/CatatanDuit.app"

xcodebuild \
  -project "$PROJECT" \
  -scheme "$APP_SCHEME" \
  -configuration Debug \
  -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath build/SimulatorBuild \
  CODE_SIGNING_ALLOWED=NO \
  build

printf '\n--- Generated test scheme ---\n'
sed -n '1,180p' "$PROJECT/xcshareddata/xcschemes/$TEST_SCHEME.xcscheme"
printf '\n--- End test scheme ---\n'

RUNTIME_ID=$(xcrun simctl list runtimes --json | python3 -c '
import json, re, sys
runtimes = [r for r in json.load(sys.stdin)["runtimes"] if r.get("isAvailable") and r["name"].startswith("iOS ")]
def key(r):
    return tuple(int(n) for n in re.findall(r"\d+", r["version"])[:2])
print(max(runtimes, key=key)["identifier"])
')

mkdir -p build/screenshots

for spec in \
  "iPhone11Pro:com.apple.CoreSimulator.SimDeviceType.iPhone-11-Pro" \
  "iPhone7Plus:com.apple.CoreSimulator.SimDeviceType.iPhone-7-Plus"
do
  NAME="${spec%%:*}"
  DEVICE_TYPE="${spec#*:}"
  DEVICE_ID=$(xcrun simctl create "CatatanDuit-$NAME" "$DEVICE_TYPE" "$RUNTIME_ID")

  xcrun simctl boot "$DEVICE_ID"
  xcrun simctl bootstatus "$DEVICE_ID" -b

  xcrun simctl install "$DEVICE_ID" "$APP_PATH"
  xcrun simctl launch "$DEVICE_ID" id.catatan.duit
  sleep 2
  xcrun simctl io "$DEVICE_ID" screenshot "build/screenshots/$NAME.png"

  set +e
  xcodebuild \
    -project "$PROJECT" \
    -scheme "$TEST_SCHEME" \
    -configuration Debug \
    -destination "platform=iOS Simulator,id=$DEVICE_ID" \
    -derivedDataPath "build/UITest-$NAME" \
    -only-testing:CatatanDuitUITests/CatatanDuitUITests/testControlsTransactionAndScrolling \
    CODE_SIGNING_ALLOWED=NO \
    test
  TEST_STATUS=$?
  set -e

  xcrun simctl io "$DEVICE_ID" screenshot "build/screenshots/$NAME-after-test.png"
  xcrun simctl shutdown "$DEVICE_ID" || true
  xcrun simctl delete "$DEVICE_ID"

  if [ "$TEST_STATUS" -ne 0 ]; then
    exit "$TEST_STATUS"
  fi
done
