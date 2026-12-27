#!/bin/bash
# Build and ad-hoc sign a local native application without installing it.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
if [[ $# -ne 1 ]]; then
  echo "Usage: bash scripts/build-app.sh /path/to/ọsịsọ.app" >&2
  exit 2
fi
app="$1"
if [[ "$(uname -s)" != Darwin ]]; then echo 'The native build requires macOS.' >&2; exit 1; fi
if [[ -e "$app" ]]; then echo "Build destination already exists: $app" >&2; exit 1; fi
/bin/bash "$root/scripts/stage-resources.sh" "$app"
echo 'Compiling native macOS application…'
/usr/bin/xcrun swiftc -swift-version 5 -O -framework Cocoa -framework WebKit -framework PDFKit -framework AVFoundation "$root/src/main.swift" -o "$app/Contents/MacOS/SpeedReader"
/usr/bin/codesign --force --sign - "$app"
/usr/bin/codesign --verify --strict "$app"
