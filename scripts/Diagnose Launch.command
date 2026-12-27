#!/bin/bash
set -u
log="$HOME/Desktop/SpeedReader-diagnostic.txt"
app='/Applications/ọsịsọ.app'
[[ -d "$HOME/Applications/ọsịsọ.app" ]] && app="$HOME/Applications/ọsịsọ.app"
{
  /usr/bin/sw_vers; /usr/bin/uname -m
  echo "Application: $app"
  /usr/bin/file "$app/Contents/MacOS/SpeedReader"
  /usr/bin/codesign --verify --strict --verbose=2 "$app"
  echo 'Launching directly; close the app to finish the log.'
  "$app/Contents/MacOS/SpeedReader"
  echo "Exit status: $?"
} 2>&1 | tee "$log"
echo "Diagnostic saved to $log"
read -r -p 'Press Return to close. ' _ || true
