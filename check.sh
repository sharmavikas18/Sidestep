#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"
check_dir="$(mktemp -d)"
trap 'rm -rf "$check_dir"' EXIT

xcrun swiftc -module-cache-path "$check_dir/cache" \
    Sources/Gesture.swift Sources/Trackpad.swift Sources/InstanceLock.swift Checks/main.swift -o "$check_dir/gesture-checks"
"$check_dir/gesture-checks"
node --test Checks/seek.test.mjs
