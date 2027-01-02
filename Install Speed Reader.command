#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
LOG="$HOME/Library/Logs/SpeedReader-install.log"
mkdir -p "$(dirname "$LOG")"
exec > >(tee "$LOG") 2>&1
trap 'echo "Installation stopped. See $LOG"; read -r -p "Press Return to close. " _ || true' ERR
if [[ "$(uname -s)" != Darwin ]]; then echo 'This installer runs on macOS only.'; exit 1; fi
if ! /usr/bin/xcode-select -p >/dev/null 2>&1 || ! /usr/bin/xcrun --find swiftc >/dev/null 2>&1; then
  echo 'Apple Command Line Tools are required for this local native build.'
  /usr/bin/xcode-select --install || true
  echo 'Complete the Apple installation, then run this installer again.'
  read -r -p 'Press Return to close. ' _ || true
  exit 0
fi
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
app="$stage/Speed Reader.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Info.plist "$app/Contents/Info.plist"
cp index.html AppIcon.icns README.txt CHANGELOG.md DOCUMENTATION.md "$app/Contents/Resources/"
echo 'Compiling native macOS application…'
/usr/bin/xcrun swiftc -swift-version 5 -O -framework Cocoa -framework WebKit -framework PDFKit -framework AVFoundation main.swift -o "$app/Contents/MacOS/SpeedReader"
/usr/bin/codesign --force --sign - "$app"
/usr/bin/codesign --verify --strict "$app"
# Preserve the previous bundle as a backup; session data lives separately.
dest='/Applications/Speed Reader.app'
if [[ ! -w /Applications ]] || [[ -e "$dest" && ! -w "$dest" ]]; then mkdir -p "$HOME/Applications"; dest="$HOME/Applications/Speed Reader.app"; fi
if /usr/bin/pgrep -x SpeedReader >/dev/null 2>&1; then echo 'Quit Speed Reader before continuing.'; read -r -p 'Press Return once closed. ' _; if /usr/bin/pgrep -x SpeedReader >/dev/null 2>&1; then echo 'Speed Reader is still running.'; exit 1; fi; fi
backup="$HOME/Library/Application Support/Speed Reader/App Backups/$(date +%Y%m%d-%H%M%S)-$$"
mkdir -p "$backup"
if [[ -e "$dest" ]]; then mv "$dest" "$backup/Speed Reader.app"; fi
if ! /usr/bin/ditto "$app" "$dest"; then
  rm -rf "$dest"
  [[ ! -e "$backup/Speed Reader.app" ]] || mv "$backup/Speed Reader.app" "$dest"
  exit 1
fi
echo "Installed: $dest"
/usr/bin/open "$dest"
echo "If the app does not launch, run the Diagnose Launch.command file."
read -r -p 'Press Return to close. ' _ || true
