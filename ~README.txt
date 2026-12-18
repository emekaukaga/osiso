ọsịsọ 0.2.4 — MAC LOCAL REBUILD

1. Extract the ZIP. Keep all files in the extracted folder.
2. Open Terminal, type bash followed by a space, drag Install ọsịsọ.command into Terminal, and press Return. Alternatively, open the .command file from Finder if macOS allows it.
3. If prompted to install Apple Command Line Tools, complete Apple's installation and run the script again.
4. The script compiles a native application for your Mac, applies a local ad-hoc signature, and installs it in /Applications (or ~/Applications if needed). Existing app bundles are backed up; saved reading data is not deleted.
5. If launch fails, run Diagnose Launch.command the same way and share SpeedReader-diagnostic.txt from your Desktop. If compilation fails, share ~/Library/Logs/SpeedReader-install.log.

This is a development build, not Apple-notarized. No global security settings need to be changed. The Swift host is supplied as source; compilation and macOS launch have not been verified on an actual Mac by the author. The included index.html is the updated reading interface, and can be opened separately for a paste-text-only fallback if desired.

Clipboard: the app now has an Edit menu with Command-V support, and the Paste dialog includes a Paste from Clipboard button that reads text directly from macOS. Click Open text to load the pasted document. Audio is available in the playback bar; choose Read + Listen or Listen only, then press Play. Use Audio settings for voices and export.

Updated icon: the new black rounded-square ọsịsọ wordmark is the installed app icon. AppIcon.png is the high-resolution master. If Finder or the Dock still displays the old icon after installation, quit and relaunch the app; remove and re-add any stale Dock shortcut if necessary.

Included documentation: ~CHANGELOG.md (cumulative release history), ~DOCUMENTATION.md (user and technical guide).

FINDER QUICK ACTION
The main installer automatically invokes the Quick Action installer without a second prompt. It installs Read in ọsịsọ into your user Library/Services, preserving an unchanged workflow in place during upgrades so Finder can retain its enablement. In Finder right-click one PDF, DOCX, DOC, RTF or TXT file and select Quick Actions > Read in ọsịsọ (it may appear under Services). If absent, choose Quick Actions > Customize and enable Read in ọsịsọ. If the old action remains visible, relaunch Finder (Option-right-click Finder in the Dock, then Relaunch), or log out and back in. Open With > ọsịsọ is an alternative. The installer does not change default document apps. See ~DOCUMENTATION.md for an Automator fallback.

The renamed application uses the existing Speed Reader session path and bundle identifier. This preserves existing saved data; opening a new document intentionally replaces the current saved session. The previous bundle is backed up outside Applications.

Finder copyright: select ọsịsọ in Applications and press Command-I (Get Info). The app bundle declares © 2026 CKU. All rights reserved.

Release validation: v0.2.4 preserves the user-confirmed v0.2.3 Finder action for Word, PDF and TXT, and leaves the reader source and branding unchanged. Copyright metadata, installer syntax and archive contents have been checked on Linux. Native appearance, compilation and enablement preservation must be confirmed on macOS. No DMG is supplied in this build; the same local compilation approach that worked for 0.1.1 is used.

Quick Action repair only: If ọsịsọ 0.2.1 or later is already installed and opens normally, run Install Read in ọsịsọ Quick Action.command without rebuilding the app. It installs the renamed workflow with Finder Quick Action icon/presentation metadata and moves aside the old workflow. If it cannot locate the app, run the full Install ọsịsọ.command. Native Finder behavior depends on macOS and whether the action is enabled.
