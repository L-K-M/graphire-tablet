#!/usr/bin/env bash
# RELEASE_POST_BUMP hook for lkm-release: increment CFBundleVersion once per release.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
current=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' Info.plist)
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $((current + 1))" Info.plist
