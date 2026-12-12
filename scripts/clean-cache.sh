#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
if pgrep -x Nofy >/dev/null; then
    echo "Nofy is running. Quit it first." >&2
    exit 1
fi
rm -rf .build build .swiftpm
echo "Caches cleared: .build, build, .swiftpm"
