# ọsịsọ — Changelog

## 0.2.4 — repository packaging revision (2026-12-26)
- Organize source, assets, documentation, scripts and Finder workflows into dedicated directories. Add root installer launchers, a relative-path native build script and portable resource-staging preflight.
- Preserve the 0.2.4 reading engine, native source, icon, app metadata, bundle identifier, session location and Finder workflow. No application version change.
- Native build / install / launch still require macOS verification; package layout and shell syntax checked on Linux.

## 0.2.4 — 2026-12-18
- Add native Finder copyright metadata: © 2026 CKU. All rights reserved.
- Preserve the single-operation installation: the main installer automatically invokes the Finder Quick Action installer. Routine updates leave identical installed workflows in place to help retain Finder enablement; separate repair remains available.
- User confirmed v0.2.3 Read in ọsịsọ works for Word, PDF and TXT after enabling it in Quick Actions > Customize.
- Keep the reader, audio, icon, workflow and session storage unchanged. Include the tilde-prefixed release documents.
- Metadata, ZIP contents and simulated installer upgrade/repair paths checked on Linux. Native Finder display and enablement preservation remain to be verified on macOS.

## 0.2.3 — 2026-12-17
- Rename Finder action to Read in ọsịsọ. Add native Quick Action presentation and icon metadata so it is intended to appear in Finder’s Quick Actions submenu, subject to macOS settings.
- Fix hard-coded path lookup: record the actual installation path, verify candidate application identity and fall back to Launch Services bundle-identifier lookup. Report the macOS error if launch fails.
- Back up the old Open in ọsịsọ workflow and include a separate Quick Action repair installer. No changes to reader, audio, icon or reading-session storage.
- Workflow plist, shell scripts and launch routing validated with simulated macOS commands; Finder placement and native launch still require macOS verification.

## 0.2.2 — 2026-12-17
- Replaced the legacy AppIcon.icns with the new lowercase ọsịsọ wordmark: dark rounded-square background, white outer letters and red central ị with both diacritics. Includes the PNG master.
- Standardized documentation filenames to ~README.txt, ~CHANGELOG.md and ~DOCUMENTATION.md in the release folder and installed app resources.
- No changes to the reading engine, audio, Quick Action, or session storage. Icon and packaging validated on Linux; native installation/Dock refresh remain unverified.

## 0.2.1 — 2026-12-17
- Renamed the application to ọsịsọ (lowercase and diacritics preserved).
- Added Finder Quick Action Open in ọsịsọ, plus Open With document association (not the default handler).
- Added external-file startup handoff after session restoration; preserved existing session path and bundle identifier.
- Back up and retire previous app copies after successful installation; refresh Services registration.
- Native Finder integration and compilation require verification on macOS.

## 0.2.0 — 2026-12-17
- Added native text-to-speech with silent reading, Read + Listen, and Listen only modes; synchronized word callbacks, voice selection, independent audio rate and background narration while app remains open.
- Added whole-document and remaining-text audio export to AIFF and M4A. MP3 is deferred.
- Retained clipboard fix, visual modes and navigation. Includes README, cumulative changelog and documentation.
- Native compile, playback and export are not yet verified on macOS. Browser interface tested with simulated native callbacks.

## 0.1.2 — 2026-12-17
- Added standard macOS Edit menu (Undo, Cut, Copy, Paste, Select All).
- Added direct Paste from Clipboard control and empty-clipboard feedback.
- Retained the existing reader, import options and session storage.
- Documented distribution includes README, changelog and user/technical guide; application code is unchanged from the original 0.1.2 release.
- Native clipboard behavior and installation of this release have not been verified on a Mac by the author.

## 0.1.1 — 2026-12-17
- Replaced the original automation launcher with a native Swift host compiled locally on macOS.
- Added installation and launch diagnostics.
- User confirmed that the repair installation opened successfully.

## 0.1.0 — 2026-12-17
- Initial desktop preview: fixed focal-letter RSVP reader, adjustable WPM, synchronized reflowed text, word seeking, progress slider, three visual modes, appearance settings and saved session.
- Native imports for PDF, Word, RTF and plain text.
- Original DMG did not launch for the user; superseded by 0.1.1.

## Planned (not shipped)
- MP3 export, iPhone PWA/native app and optional cross-device position sync.
- OCR for scanned PDFs, EPUB support and reading statistics.
