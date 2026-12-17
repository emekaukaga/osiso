SPEED READER — 0.1.0 / PREVIEW

INSTALL
1. Open Speed Reader.dmg and drag Speed Reader.app into Applications.
2. Eject the disk image. Open Speed Reader from Applications.
3. This is an unsigned/unnotarized development preview. macOS may block it.
   Review the app and its source before choosing whether to approve it in
   System Settings > Privacy & Security. Do not disable Gatekeeper globally.
   If the disk image cannot be mounted, use the ZIP distribution instead.

The app uses built-in macOS WebKit, PDFKit, textutil and JavaScript for
Automation. No subscription, Python, Node, or network connection is needed.
Designed for macOS 12+ on Apple silicon and Intel; native launch and imports
have not been verified on an actual Mac. The reading interface was tested
in Chromium on Linux. A development preview is not a notarized release.

READING
Import: selectable-text PDF, DOCX/DOC, RTF, TXT; or paste text.
Space: play/pause. Left/right arrows: previous/next sentence.
Double-click any word in the text pane to jump there. The progress slider
seeks by word. Scroll manually while playback continues; auto-follow returns
2 seconds after scrolling ends (configurable). Switch between Focus, Split
and Text without losing your place. Enter any speed from 100–1500 WPM.
PDF content is extracted into flowing text, not a facsimile of the PDF.
Complex layouts, tables, footnotes and multi-column PDF reading order may
need preprocessing. Scanned/image-only PDFs are not supported yet.

PRIVACY
The application runs locally and does not send documents over the network.
The current extracted document, position and settings are saved in
~/Library/Application Support/Speed Reader/session.json and may also be
stored in the local WebKit data store. Clear saved session in Settings.

Audio narration, OCR and EPUB are planned, not included in this preview.
