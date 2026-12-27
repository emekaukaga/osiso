# ọsịsọ — Documentation
Version 0.2.4 | 2026-12-18 | Development preview

## Requirements and distribution
macOS with Apple Command Line Tools (Swift compiler and Cocoa, WebKit, PDFKit and AVFoundation SDKs). The local build targets the architecture of the Mac running the installer. No minimum macOS version has been independently verified. The package is not Apple-notarized; the installer signs the built application locally. See [INSTALLATION.md](INSTALLATION.md) for setup and diagnostics.

## Getting started
1. Open ọsịsọ from Applications (or ~/Applications if installed there).
2. Click Import to select a PDF, DOCX, DOC, RTF or TXT file. PDF text is extracted page by page; the lower reader displays reflowed text, not a facsimile of the original pages. Scans without embedded text are unsupported.
3. Alternatively, click Paste, use Command-V or Paste from Clipboard, then Open text.
4. Select a visual mode and WPM, then press Play. Use the progress slider or double-click a word to seek.

## Reading modes
- Focus: single-word RSVP with a fixed red focal letter.
- Split: RSVP above synchronized follow-along text; surrounding words are dimmed.
- Text: follow-along text without the RSVP panel.

## Navigation and settings
- The bottom-right speed control supports 100–1,500 words per minute, with presets.
- Previous/next buttons navigate by sentence. The progress slider seeks through indexed words.
- Manual scrolling does not change the playback position. Auto-follow returns to the current word after the selected delay (default two seconds); use Auto-follow to return immediately.
- Double-clicking a word intentionally changes the playback position.
- Settings: dark/light/system appearance, optional punctuation pauses, auto-follow delay (1/2/3 seconds), and document text size.
- Clear saved session replaces the saved document with the sample. Keep original files separately.

## Keyboard shortcuts
| Shortcut | Action |
|---|---|
| Space | Play / pause outside input fields and dialogs |
| Left / Right arrow | Previous / next sentence |
| Command-O | Import document |
| Command-V | Paste into focused text editor |
| Command-X / C / A | Cut / copy / select all in appropriate editing context |
| Command-Q | Quit |

## Architecture and storage
- Native Swift AppKit host embeds a local WKWebView.
- PDFKit extracts PDF text; macOS textutil converts supported Word/RTF/text files.
- HTML/CSS/JavaScript implements the shared word index, playback timer, visual modes, settings and navigation. Native bridge handles file import, clipboard and session persistence.
- Session file: ~/Library/Application Support/Speed Reader/session.json. This contains document text, position and preferences; it is not encrypted by the application. Web storage is also used by the interface. Do not assume saved documents are protected beyond normal operating-system access controls.
- The installer preserves the session file and backs up an existing application bundle before replacing it. Copy the session file separately before an update if it is important to you.
- The reader operates locally without a required network service. The browser-only index.html fallback supports plain text and pasted text, not native PDF/Word conversion.

## Limitations and testing
- OCR, EPUB and MP3 export are not implemented. AIFF and M4A export are included.
- Complex PDFs (columns, tables, unusual reading order) may extract imperfectly. Formatting and illustrations are not preserved in the reflowed reader.
- The user confirmed the 0.1.1 repair installation worked and the v0.2.3 Quick Action successfully opens Word, PDF and TXT after enabling it in Finder Customize. The v0.2.4 reader source is unchanged. Native installation, Finder copyright display, audio playback and export are not newly verified in this environment.
- For troubleshooting run Diagnose Launch.command; compilation logs are at ~/Library/Logs/SpeedReader-install.log.

## Audio playback and export
Use the audio toggle in the playback bar or the mode selector: Silent, Read + Listen or Listen only. Press Play to start at the current word. Narration owns the playback clock while enabled; visual WPM remains saved but is disabled in audio mode. The rate multiplier (0.5×–2.5×) is relative to the native speech rate; exact spoken WPM varies by voice and content. Use Audio settings to select an installed voice and export all or remaining text as AIFF/M4A. Narration uses AVSpeechSynthesizer word-range callbacks; seeking or changing voice/rate restarts at the selected word. Some punctuation, abbreviations or pronunciation boundaries may not map one-to-one. Background listening continues while another app is active, but not when the reader quits. Installed voices may need to be downloaded using macOS settings before offline use. Export uses macOS say and afconvert; voice availability and rate mapping may differ from live narration. Audio is generated locally. Keep the app open until export completes.

## Finder integration
Right-click one supported document in Finder > Quick Actions > Read in ọsịsọ. Finder may place the action under Services. If hidden, enable it via Quick Actions > Customize; if necessary log out/in. The primary installer automatically invokes the Quick Action installer. It copies a missing or changed workflow into ~/Library/Services, keeps an identical workflow in place on routine updates, backs up the superseded Open in ọsịsọ workflow, records the installed app path and registers the application as an alternate viewer. Finder enablement is controlled by macOS; if necessary, enable the action through Customize. Open With > ọsịsọ also works once macOS recognizes the association. A document opens in the current window, paused at the beginning; this intentionally replaces the previous current document. If selected before startup, the app restores preferences first, then imports the selected file. The workflow accepts one file per run and rejects unsupported extensions. No default file associations are changed.

Manual fallback if the bundled workflow does not register: Open Automator, create Quick Action, choose files or folders in Finder, add Run Shell Script, choose /bin/bash and Pass input as arguments. Paste the included [Quick Action Script.txt](../scripts/Quick%20Action%20Script.txt) contents, save as Read in ọsịsọ. The script checks for a supported file and launches the installed app using its recorded location, the Applications folders, or its stable bundle identifier. Finder may expose this fallback action for unsupported file types, which the script rejects.

## Roadmap
Future: MP3 export, OCR, EPUB, iPhone installable PWA or native app without iTunes, optional cross-device progress. No iPhone build is included.

## Branding
The app uses the lowercase ọsịsọ wordmark with a red central ị and white outer letters on a rounded charcoal square. AppIcon.icns is the macOS icon resource; AppIcon.png is the high-resolution master. The bundle identifier and session directory remain unchanged.

Quick Action repair only: If ọsịsọ 0.2.1 or later is already installed and opens normally, run Install Read in ọsịsọ Quick Action.command without rebuilding the app. It installs the renamed workflow with Finder Quick Action icon/presentation metadata and moves aside the old workflow. If it cannot locate the app, run the full Install ọsịsọ.command. Native Finder behavior depends on macOS and whether the action is enabled.

## Release metadata
Finder Get Info displays the app name, version and copyright notice. App bundle Info.plist uses NSHumanReadableCopyright = © 2026 CKU. All rights reserved. This field, the lowercase branding, the single-operation installer, and the traditional tilde-prefixed documentation names inside the installed bundle are retained. The repository uses conventional Markdown filenames.
