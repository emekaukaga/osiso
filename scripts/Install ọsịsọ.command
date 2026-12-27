#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
# Portable packaging preflight; does not install or modify the user's files.
if [[ "${1:-}" == "--check" ]]; then
  stage=$(mktemp -d)
  trap 'rm -rf "$stage"' EXIT
  /bin/bash "$root/scripts/stage-resources.sh" "$stage/ọsịsọ.app"
  [[ -s "$root/src/main.swift" && -s "$root/scripts/build-app.sh" ]]
  /bin/bash "$root/scripts/Install Read in ọsịsọ Quick Action.command" --check
  echo 'Resource staging and installer paths verified. No native build was attempted.'
  exit 0
fi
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
/bin/bash "$root/scripts/build-app.sh" "$app"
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
lsreg='/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister'
for old in '/Applications/Speed Reader.app' "$HOME/Applications/Speed Reader.app" '/Applications/ọsịsọ.app' "$HOME/Applications/ọsịsọ.app"; do
  [[ "$old" != "$dest" ]] || continue
  if [[ -d "$old" && -w "$(dirname "$old")" ]]; then
    tag=system; [[ "$old" == "$HOME/"* ]] && tag=user
    [[ ! -x "$lsreg" ]] || "$lsreg" -u "$old" || true
    mv "$old" "$backup/${old##*/}-$tag.app" || echo "Could not retire $old; remove the old copy manually if desired."
  fi
done
# Register the installed app and retain its actual path for the workflow.
[[ ! -x "$lsreg" ]] || "$lsreg" -f "$dest" || true
state="$HOME/Library/Application Support/Speed Reader/installed-app-path.txt"
mkdir -p "$(dirname "$state")"
printf '%s\n' "$dest" > "$state"
# Automatically install or update the Finder Quick Action. The helper leaves an unchanged workflow in place.
if ! /bin/bash "$root/scripts/Install Read in ọsịsọ Quick Action.command" --no-prompt; then
  echo "The app installed, but Quick Action setup failed. Run the separate Quick Action installer again."
fi
echo "Installed: $dest"
/usr/bin/open "$dest"
echo "If the app does not launch, run the Diagnose Launch.command file."
read -r -p 'Press Return to close. ' _ || true
