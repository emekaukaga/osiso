#!/bin/bash
# Copy repository resources to the paths expected by the native application.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
if [[ $# -ne 1 ]]; then
  echo "Usage: bash scripts/stage-resources.sh /path/to/ọsịsọ.app" >&2
  exit 2
fi
app="$1"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$root/src/Info.plist" "$app/Contents/Info.plist"
cp "$root/src/index.html" "$root/assets/AppIcon.icns" "$root/assets/AppIcon.png" "$root/scripts/Quick Action Script.txt" "$app/Contents/Resources/"
# Preserve established installed-resource filenames; the repository uses standard names.
cp "$root/docs/INSTALLATION.md" "$app/Contents/Resources/~README.txt"
cp "$root/CHANGELOG.md" "$app/Contents/Resources/~CHANGELOG.md"
cp "$root/docs/DOCUMENTATION.md" "$app/Contents/Resources/~DOCUMENTATION.md"
