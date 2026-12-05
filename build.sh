#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"
destination="${1:-$PWD/build}"
mkdir -p "$destination"
destination="$(cd "$destination" && pwd)"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
bundle="$destination/Sidestep.app"
mkdir -p "$bundle/Contents/MacOS" "$bundle/Contents/Resources"

for architecture in ${SIDESTEP_ARCHS:-arm64 x86_64}; do
    xcrun swiftc -swift-version 5 -module-cache-path "$destination/.module-cache/$architecture" \
        -target "$architecture-apple-macos13" -O \
        Sources/*.swift -o "$scratch/Sidestep-$architecture"
done

xcrun lipo -create "$scratch"/Sidestep-* \
    -output "$bundle/Contents/MacOS/Sidestep"
cp Info.plist "$bundle/Contents/Info.plist"
if [[ -f Sidestep.icns ]]; then
    cp Sidestep.icns "$bundle/Contents/Resources/"
fi
/usr/bin/codesign --force --sign - "$bundle"
/usr/bin/codesign --verify --strict "$bundle"
