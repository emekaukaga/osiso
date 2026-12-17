SPEED READER 0.1.2 — MAC LOCAL REBUILD

1. Extract the ZIP. Keep all files in the extracted folder.
2. Open Terminal, type bash followed by a space, drag Install Speed Reader.command into Terminal, and press Return. Alternatively, open the .command file from Finder if macOS allows it.
3. If prompted to install Apple Command Line Tools, complete Apple's installation and run the script again.
4. The script compiles a native application for your Mac, applies a local ad-hoc signature, and installs it in /Applications (or ~/Applications if needed). Existing app bundles are backed up; saved reading data is not deleted.
5. If launch fails, run Diagnose Launch.command the same way and share SpeedReader-diagnostic.txt from your Desktop. If compilation fails, share ~/Library/Logs/SpeedReader-install.log.

This is a development build, not Apple-notarized. No global security settings need to be changed. The Swift host is supplied as source; compilation and macOS launch have not been verified on an actual Mac by the author. The included index.html is the updated reading interface, and can be opened separately for a paste-text-only fallback if desired.

Paste fix: the app now has an Edit menu with Command-V support, and the Paste dialog includes a Paste from Clipboard button that reads text directly from macOS. Click Open text to load the pasted document. Audio is not included in this release.

Included documentation: CHANGELOG.md (cumulative release history), DOCUMENTATION.md (user and technical guide).
