#!/usr/bin/env bash
# Cuts a Graphire Tablet release: bumps Info.plist and the README marker,
# increments CFBundleVersion, commits, tags "v<version>", and with --push
# pushes branch + tag. The tag triggers .github/workflows/release.yml.
#
# Usage: scripts/release.sh [X.Y.Z] [--push]
# Shared engine: https://github.com/L-K-M/release-tool (this stub only sets config).
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

export RELEASE_APP_NAME="Graphire Tablet"
export RELEASE_KIND="plist"
export RELEASE_PLIST="Info.plist"
export RELEASE_POST_BUMP="scripts/increment-bundle-version.sh"
export RELEASE_CI_NOTE="CI will now build, test and publish the signed macOS app zip on the GitHub Release."
export RELEASE_INVOKED_AS="scripts/release.sh"

BIN="${LKM_RELEASE_BIN:-lkm-release}"
command -v "$BIN" >/dev/null 2>&1 || {
  echo "error: lkm-release not found — clone https://github.com/L-K-M/release-tool and run ./install.sh" >&2
  exit 1
}
exec "$BIN" "$@"
