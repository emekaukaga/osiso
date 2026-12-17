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
app="$stage/ọsịsọ.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Info.plist "$app/Contents/Info.plist"
cp index.html AppIcon.icns README.txt CHANGELOG.md DOCUMENTATION.md "$app/Contents/Resources/"
echo 'Compiling native macOS application…'
/usr/bin/xcrun swiftc -swift-version 5 -O -framework Cocoa -framework WebKit -framework PDFKit -framework AVFoundation main.swift -o "$app/Contents/MacOS/SpeedReader"
/usr/bin/codesign --force --sign - "$app"
/usr/bin/codesign --verify --strict "$app"
# Preserve the previous bundle as a backup; session data lives separately.
dest='/Applications/ọsịsọ.app'
if [[ ! -w /Applications ]] || [[ -e "$dest" && ! -w "$dest" ]]; then mkdir -p "$HOME/Applications"; dest="$HOME/Applications/ọsịsọ.app"; fi
if /usr/bin/pgrep -x SpeedReader >/dev/null 2>&1; then echo 'Quit ọsịsọ before continuing.'; read -r -p 'Press Return once closed. ' _; if /usr/bin/pgrep -x SpeedReader >/dev/null 2>&1; then echo 'ọsịsọ is still running.'; exit 1; fi; fi
backup="$HOME/Library/Application Support/Speed Reader/App Backups/$(date +%Y%m%d-%H%M%S)-$$"
mkdir -p "$backup"
if [[ -e "$dest" ]]; then mv "$dest" "$backup/ọsịsọ.app"; fi
if ! /usr/bin/ditto "$app" "$dest"; then
  rm -rf "$dest"
  [[ ! -e "$backup/ọsịsọ.app" ]] || mv "$backup/ọsịsọ.app" "$dest"
  exit 1
fi
# Retire the old app only after the new signed bundle has been installed.
for old in '/Applications/Speed Reader.app' "$HOME/Applications/Speed Reader.app"; do
  if [[ -d "$old" && -w "$(dirname "$old")" ]]; then
    tag=system; [[ "$old" == "$HOME/"* ]] && tag=user
    mv "$old" "$backup/Speed Reader-$tag.app" || echo "Could not retire $old; remove the old copy manually if desired."
  fi
done
services="$HOME/Library/Services"
mkdir -p "$services"
workflow="$services/Open in ọsịsọ.workflow"
if [[ -e "$workflow" ]]; then mv "$workflow" "$backup/Open in ọsịsọ.workflow"; fi
/usr/bin/ditto 'Open in ọsịsọ.workflow' "$workflow"
# Register the bundle's document associations without changing default file handlers.
lsreg='/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister'
[[ ! -x "$lsreg" ]] || "$lsreg" -f "$dest" || true
echo "Installed: $dest"
echo "Finder Quick Action installed at: $workflow"
echo "If absent in Finder, enable it via Quick Actions > Customize or log out and back in."
/usr/bin/open "$dest"
echo "If the app does not launch, run the Diagnose Launch.command file."
read -r -p 'Press Return to close. ' _ || true
