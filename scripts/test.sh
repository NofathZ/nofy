#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
PLUGINS="$(dirname "$(xcrun --find swift-frontend)")/../lib/swift/host/plugins/testing"
if [ -d "$PLUGINS" ] && [ "$(xcode-select -p)" = "/Library/Developer/CommandLineTools" ]; then
    swift test -Xswiftc -plugin-path -Xswiftc "$PLUGINS" "$@"
else
    swift test "$@"
fi
