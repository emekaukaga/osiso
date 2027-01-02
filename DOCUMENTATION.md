# Speed Reader — Documentation
Version 0.1.2 | 2026-12-17 | Development preview

## Requirements and distribution
macOS with Apple Command Line Tools (Swift compiler and Cocoa, WebKit and PDFKit SDKs). The local build targets the architecture of the Mac running the installer. No minimum macOS version has been independently verified. The package is not Apple-notarized; the installer signs the built application locally. See README.txt for setup and diagnostics.

## Getting started
1. Open Speed Reader from Applications (or ~/Applications if installed there).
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
- Audio playback and export, OCR and EPUB are not implemented.
- Complex PDFs (columns, tables, unusual reading order) may extract imperfectly. Formatting and illustrations are not preserved in the reflowed reader.
- The author has not verified the 0.1.2 native clipboard, compilation or launch on actual macOS. The user confirmed the preceding 0.1.1 repair installation worked. This documentation-only repackaging does not modify the application code.
- For troubleshooting run Diagnose Launch.command; compilation logs are at ~/Library/Logs/SpeedReader-install.log.
