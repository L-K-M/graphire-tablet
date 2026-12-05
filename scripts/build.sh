#!/usr/bin/env bash
# Build Graphire Tablet, run its standalone tests, package the macOS app and
# optionally install it. There is one native target: macOS arm64.
#
# Usage: scripts/build.sh [--check] [--debug] [--install] [--no-reveal]
# --install replaces /Applications/Graphire Tablet.app and reopens it only when
# it was already running. The output zip is dist/GraphireTablet-v<version>-macos-arm64.zip.
set -uo pipefail

SELF="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT" || exit 1
usage() { awk 'NR==1 && /^#!/ {next} /^#/ {sub(/^# ?/,""); print; next} {exit}' "$SELF"; exit "${1:-0}"; }

CHECK=false DEBUG=false INSTALL=false NO_REVEAL=false
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage 0 ;;
    --check) CHECK=true; shift ;;
    --debug) DEBUG=true; shift ;;
    --install) INSTALL=true; shift ;;
    --no-reveal) NO_REVEAL=true; shift ;;
    *) echo "error: unknown argument: $1" >&2; usage 1 ;;
  esac
done

if [[ "$(uname -s)" != Darwin ]]; then
  echo "error: Graphire Tablet builds only on macOS" >&2; exit 1
fi
if ! command -v swiftc >/dev/null 2>&1; then
  echo "error: swiftc not found — install Xcode or the Command Line Tools" >&2; exit 1
fi

VERSION=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Info.plist)
ZIP="dist/GraphireTablet-v${VERSION}-macos-arm64.zip"
APP="build/Graphire Tablet.app"
if $CHECK; then
  echo "Graphire Tablet build"
  if $DEBUG; then echo "  target:  macOS arm64 (debug)"; else echo "  target:  macOS arm64 (release)"; fi
  echo "  app:     $APP"
  echo "  zip:     $ZIP"
  echo "  tests:   mouse calibration, puck motion, tablet illustration"
  echo "  install: $INSTALL"
  exit 0
fi

FAILED=0
run() {
  echo "==> $*"
  "$@"
  local status=$?
  if [[ $status -ne 0 ]]; then echo "!! failed ($status): $*" >&2; FAILED=1; fi
  return 0
}

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" build/tests dist
cp Info.plist "$APP/Contents/Info.plist"
cp LICENSE "$APP/Contents/Resources/LICENSE"
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
cp Resources/Third-Party-Notices.txt "$APP/Contents/Resources/Third-Party-Notices.txt"
cp -R Resources/DeviceArt "$APP/Contents/Resources/"

SWIFTFLAGS=(-swift-version 5 -target arm64-apple-macos13.0 -parse-as-library)
if $DEBUG; then SWIFTFLAGS+=(-g); else SWIFTFLAGS+=(-O); fi
run swiftc "${SWIFTFLAGS[@]}" Sources/*.swift -o "$APP/Contents/MacOS/GraphireTablet"

IDENTITY=$(security find-identity -v -p codesigning 2>/dev/null | awk -F'"' '/Apple Development/ {print $2; exit}')
if [[ -f "$APP/Contents/MacOS/GraphireTablet" ]]; then
  run codesign --force --options runtime --sign "${IDENTITY:--}" "$APP"
fi

run swiftc Sources/MouseCalibration.swift Sources/MouseJitterCalibration.swift Sources/PuckMotion.swift Sources/Settings.swift Sources/Displays.swift Tests/MouseCalibrationTests.swift -o build/tests/mouse-calibration
[[ -x build/tests/mouse-calibration ]] && run build/tests/mouse-calibration
run swiftc Sources/PuckMotion.swift Tests/PuckMotionTests.swift -o build/tests/puck-motion
[[ -x build/tests/puck-motion ]] && run build/tests/puck-motion
run swiftc Sources/Models.swift Tests/TabletIllustrationTests.swift -o build/tests/tablet-illustration
[[ -x build/tests/tablet-illustration ]] && run build/tests/tablet-illustration "$APP"

if [[ -f "$APP/Contents/MacOS/GraphireTablet" ]]; then
  rm -f "$ZIP"
  echo "==> package $ZIP"
  if ! (cd build && zip -X -qry "../$ZIP" "Graphire Tablet.app"); then
    echo "!! failed to package $ZIP" >&2
    FAILED=1
  fi
fi

if $INSTALL && [[ -f "$APP/Contents/MacOS/GraphireTablet" ]]; then
  WAS_RUNNING=false
  if pgrep -x GraphireTablet >/dev/null 2>&1; then
    WAS_RUNNING=true
    osascript -e 'tell application id "ch.lkmc.GraphireTablet" to quit' >/dev/null 2>&1 || true
    sleep 1
  fi
  rm -rf "/Applications/Graphire Tablet.app"
  run ditto "$APP" "/Applications/Graphire Tablet.app"
  if $WAS_RUNNING && [[ -d "/Applications/Graphire Tablet.app" ]]; then
    open "/Applications/Graphire Tablet.app"
  fi
fi

echo
if [[ $FAILED -eq 0 ]]; then
  echo "Summary: succeeded"
  echo "  app: $APP"
  echo "  zip: $ZIP"
  $NO_REVEAL || open dist
else
  echo "Summary: failed" >&2
fi
exit "$FAILED"
