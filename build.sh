#!/bin/bash
# Compatibility wrapper for the pre-standardization entry point.
set -euo pipefail
cd "$(dirname "$0")"
if [[ "${1:-}" == "install" ]]; then
  shift
  exec scripts/build.sh --install "$@"
fi
exec scripts/build.sh "$@"
