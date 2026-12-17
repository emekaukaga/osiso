#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ ! -d "Speed Reader.app" ]]; then echo 'Speed Reader.app must be in the same folder.'; exit 1; fi
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
/usr/bin/ditto "Speed Reader.app" "$stage/Speed Reader.app"
chmod +x "$stage/Speed Reader.app/Contents/MacOS/SpeedReader"
# Local ad-hoc signature, not Apple notarization.
/usr/bin/codesign --force --sign - "$stage/Speed Reader.app" || true
ln -s /Applications "$stage/Applications"
cp README.txt "$stage/README.txt"
/usr/bin/hdiutil create -volname 'Speed Reader' -srcfolder "$stage" -ov -format UDZO "$PWD/Speed Reader Local.dmg"
echo "Created: $PWD/Speed Reader Local.dmg"
