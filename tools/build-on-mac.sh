#!/bin/bash
# Runs on a cloud Mac: build-on-mac.sh PROJECT mac|iphone
# Tests, builds, launches and photographs one project.
set -uo pipefail
P="${1:-}"; PART="${2:-}"
[[ "$P" =~ ^[A-Za-z][A-Za-z0-9]*$ ]] || { echo "Project names use letters and numbers only."; exit 1; }
ROOT="$PWD"; OUT="$ROOT/out"; mkdir -p "$OUT/logs"
[ -d "projects/$P" ] || { echo "There is no folder projects/$P"; exit 1; }
cd "projects/$P"
ID="com.example.$P"
DD="$ROOT/out-build"
STATUS=0
SECONDS=0
note() { printf '%s\t%s\t%s\n' "$1" "$2" "$SECONDS" >> "$OUT/steps-$PART.tsv"; echo "== $2: $1 (at $SECONDS seconds)"; [ "$1" = ok ] || [ "$1" = skipped ] || STATUS=1; }
finish() { exit "$STATUS"; }

if [ "$PART" = iphone ]; then
  # Start the iPhone now, in the background: it takes a while to wake up
  PHONE=$(xcrun simctl list devices available -j | python3 "$ROOT/tools/pick_phone.py")
  [ -n "$PHONE" ] || { note failed "Finding an iPhone simulator"; finish; }
  xcrun simctl boot "$PHONE" &
else
  # Tests
  if swift test 2>&1 | tee "$OUT/logs/tests.txt"; then note ok "Tests"; else note failed "Tests"; fi
fi

# The tour: tour.txt becomes a test that uses the app like a person would
TOUR=no; mkdir -p "$DD/Tour"
if [ -f tour.txt ]; then
  if python3 "$ROOT/tools/tour.py" steps tour.txt "$DD/Tour/Steps.swift" 2>&1 | tee "$OUT/logs/tour-text.txt"; then TOUR=yes
  else note failed "Reading tour.txt"; fi
fi
[ "$TOUR" = yes ] || echo 'let tourSteps: [Step] = []' > "$DD/Tour/Steps.swift"
cp "$ROOT/tools/tour/TourTests.swift" "$DD/Tour/"

# Xcode project, made fresh each time so you never have to edit one
cat > project.yml <<YML
name: $P
options:
  deploymentTarget:
    iOS: "17.0"
    macOS: "14.0"
settings:
  base:
    SWIFT_VERSION: "5.0"
    PRODUCT_NAME: $P
    PRODUCT_BUNDLE_IDENTIFIER: $ID
    MARKETING_VERSION: "1.0"
    CURRENT_PROJECT_VERSION: "1"
    GENERATE_INFOPLIST_FILE: YES
    CODE_SIGN_STYLE: Manual
    CODE_SIGN_IDENTITY: "-"
targets:
  ${P}Phone:
    type: application
    platform: iOS
    sources: [App, Core]
    scheme: { testTargets: [${P}PhoneTour] }
    settings:
      base:
        INFOPLIST_KEY_UILaunchScreen_Generation: YES
        TARGETED_DEVICE_FAMILY: "1,2"
  ${P}Mac:
    type: application
    platform: macOS
    sources: [App, Core]
    scheme: { testTargets: [${P}MacTour] }
  ${P}PhoneTour:
    type: bundle.ui-testing
    platform: iOS
    sources: [../../out-build/Tour]
    dependencies: [{ target: ${P}Phone }]
    settings: { base: { PRODUCT_NAME: ${P}PhoneTour, PRODUCT_BUNDLE_IDENTIFIER: $ID.tour } }
  ${P}MacTour:
    type: bundle.ui-testing
    platform: macOS
    sources: [../../out-build/Tour]
    dependencies: [{ target: ${P}Mac }]
    settings: { base: { PRODUCT_NAME: ${P}MacTour, PRODUCT_BUNDLE_IDENTIFIER: $ID.tour } }
YML
if ! xcodegen generate; then note failed "Xcode project"; finish; fi

build() { # scheme, destination, log
  xcodebuild -project "$P.xcodeproj" -scheme "$1" -configuration Debug \
    -destination "$2" -derivedDataPath "$DD" \
    COMPILER_INDEX_STORE_ENABLE=NO ONLY_ACTIVE_ARCH=YES build 2>&1 | tee "$OUT/logs/$3.txt" | sed -nE '/error:|warning: |BUILD/p'
  return "${PIPESTATUS[0]}"
}

tour() { # scheme, destination, name for people
  [ "$TOUR" = yes ] || return 0
  local result=ok
  xcodebuild -project "$P.xcodeproj" -scheme "$1" -configuration Debug -destination "$2" \
    -derivedDataPath "$DD" -resultBundlePath "$DD/$PART.xcresult" -parallel-testing-enabled NO \
    COMPILER_INDEX_STORE_ENABLE=NO ONLY_ACTIVE_ARCH=YES test 2>&1 | tee "$OUT/logs/tour-$PART.txt" | sed -nE '/error:|TEST /p'
  [ "${PIPESTATUS[0]}" = 0 ] || result=failed
  xcrun xcresulttool export attachments --path "$DD/$PART.xcresult" --output-path "$DD/photos" \
    && python3 "$ROOT/tools/tour.py" photos "$DD/photos" "$OUT" "$PART" || echo "No tour photos"
  note "$result" "$3 tour"
}

if [ "$PART" = iphone ]; then
if build "${P}Phone" "platform=iOS Simulator,id=$PHONE" iphone-build; then
  note ok "iPhone build"
  APP="$DD/Build/Products/Debug-iphonesimulator/$P.app"
  ditto -c -k --keepParent "$APP" "$OUT/$P-iphone-simulator.zip"
  if xcrun simctl bootstatus "$PHONE" -b && note ok "iPhone awake" \
     && xcrun simctl install "$PHONE" "$APP" && xcrun simctl launch "$PHONE" "$ID"; then
    xcrun simctl status_bar "$PHONE" override --time 9:41 --batteryState charged --batteryLevel 100 || true
    sleep 10
    xcrun simctl io "$PHONE" screenshot "$OUT/iphone-light.png"
    xcrun simctl ui "$PHONE" appearance dark; sleep 4
    xcrun simctl io "$PHONE" screenshot "$OUT/iphone-dark.png"
    if xcrun simctl spawn "$PHONE" launchctl list | grep "$ID" >/dev/null; then note ok "iPhone launch"
    else note failed "iPhone launch (the app closed by itself)"; fi
    xcrun simctl ui "$PHONE" appearance light
    xcrun simctl io "$PHONE" recordVideo --codec h264 --force "$OUT/iphone-tour.mp4" & FILM=$!
    tour "${P}Phone" "platform=iOS Simulator,id=$PHONE" iPhone
    kill -INT "$FILM"; wait "$FILM" || true
    [ "$TOUR" = yes ] || rm -f "$OUT/iphone-tour.mp4"
  else note failed "iPhone launch"; fi
else note failed "iPhone build"; fi
finish
fi

if build "${P}Mac" "platform=macOS" mac-build; then
  note ok "Mac build"
  APP="$DD/Build/Products/Debug/$P.app"
  ditto -c -k --keepParent "$APP" "$OUT/$P-mac.zip"
  if open "$APP" && sleep 8 && screencapture -x "$OUT/mac.png"; then note ok "Mac screenshot"
  else note skipped "Mac screenshot"; fi
  tour "${P}Mac" "platform=macOS" Mac
else note failed "Mac build"; fi
finish
