#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
name='Read in ọsịsọ.workflow'
source="$root/workflows/$name"
[[ -s "$source/Contents/document.wflow" && -s "$source/Contents/Info.plist" ]] || { echo 'The workflow is missing. Extract the complete package.' >&2; exit 1; }
if [[ "${1:-}" == "--check" ]]; then
  echo 'Quick Action workflow paths verified.'
  exit 0
fi
if [[ "$(uname -s)" != Darwin ]]; then echo 'This installer runs on macOS only.'; exit 1; fi
quiet=false
if [[ "${1:-}" == "--no-prompt" ]]; then quiet=true; fi
services="$HOME/Library/Services"
backup="$HOME/Library/Application Support/Speed Reader/Workflow Backups/$(date +%Y%m%d-%H%M%S)-$$"
dest="$services/$name"
old="$services/Open in ọsịsọ.workflow"
mkdir -p "$services"
# During a normal app upgrade, leave the already-installed, identical workflow
# untouched so that Finder can retain the user's existing Quick Action setting.
# Running this command separately still performs a repair/reinstall.
if $quiet && [[ ! -e "$old" ]] &&
   /usr/bin/cmp -s "$source/Contents/Info.plist" "$dest/Contents/Info.plist" &&
   /usr/bin/cmp -s "$source/Contents/document.wflow" "$dest/Contents/document.wflow"; then
  echo 'Read in ọsịsọ is already installed and up to date; existing workflow left in place.'
  exit 0
fi
mkdir -p "$backup"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
/usr/bin/ditto "$source" "$stage/$name"
/usr/bin/plutil -lint "$stage/$name/Contents/Info.plist" "$stage/$name/Contents/document.wflow"
# Move aside only this app's own old/new workflows, preserving copies.
if [[ -e "$dest" ]]; then mv "$dest" "$backup/$name"; fi
if [[ -e "$old" ]]; then mv "$old" "$backup/Open in ọsịsọ.workflow"; fi
if ! /usr/bin/ditto "$stage/$name" "$dest"; then
  rm -rf "$dest"
  [[ ! -e "$backup/$name" ]] || mv "$backup/$name" "$dest"
  [[ ! -e "$backup/Open in ọsịsọ.workflow" ]] || mv "$backup/Open in ọsịsọ.workflow" "$old"
  exit 1
fi
pbs=/System/Library/CoreServices/pbs
if [[ -x "$pbs" ]]; then "$pbs" -update >/dev/null 2>&1 || true; fi
echo "Installed: $dest"
echo 'Right-click a supported document > Quick Actions > Read in ọsịsọ.'
echo 'If it is hidden, use Quick Actions > Customize and enable Read in ọsịsọ.'
echo 'If Finder shows the old action, relaunch Finder or log out and back in.'
if ! $quiet; then read -r -p 'Press Return to close. ' _ || true; fi
