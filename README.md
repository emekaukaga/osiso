# ọsịsọ

**Multimodal reading for macOS — read, listen, and follow along.**

![ọsịsọ interface preview](assets/Preview.png)

ọsịsọ is a research-informed reading application developed at AUSTERE Labs. It grew out of an interest in [Rapid Serial Visual Presentation (RSVP)](https://en.wikipedia.org/wiki/Rapid_serial_visual_presentation) and inspiration from a speed-reading video, combined with an earlier [PDF-to-audio tool](https://github.com/emekaukaga/pdf_to_mp3) I built during Harvard Kennedy School's Public Leadership Credential program to convert assigned readings into audiobooks.

Rather than only accelerating visual reading or converting documents to speech, ọsịsọ combines both approaches in a single interface. Users can read silently, listen independently, or follow the text as narration advances through a document.

## Features

- **RSVP speed reading:** fixed focal-letter presentation, configurable 100–1,500 WPM, speed presets and optional punctuation pauses.
- **Visual reading modes:** Focus (one word), Split (RSVP with synchronized text) and Text (continuous follow-along text).
- **Audio modes:** silent reading, synchronized Read + Listen, and Listen only, with locally installed macOS voices and independent narration rate.
- **Audiobook export:** export an entire document or the remaining text as AIFF or M4A.
- **Document import:** PDF, DOCX, DOC, RTF and TXT, plus direct clipboard input.
- **Navigation:** word-level progress and seeking, sentence navigation, keyboard shortcuts, automatic follow-along and remaining-reading-time estimates.
- **Personalization:** dark, light and system appearance; adjustable text size and auto-follow timing; local session persistence.
- **macOS integration:** Finder Quick Action ("Read with ọsịsọ"), Open With support, native menus and local application installation.

## Install on macOS

1. Download and extract the complete release ZIP (or clone this repository).
2. Open Terminal in the extracted folder and run:

   ```bash
   bash "Install ọsịsọ.command"
   ```

   Alternatively, open the root installer in Finder if macOS permits it.
3. Complete the Apple Command Line Tools installation if prompted, then rerun the command.

The installer locally compiles and signs the native application, installs it in Applications (or your user Applications folder if required), and installs the Finder Quick Action. Existing application bundles are backed up; saved reading sessions remain in the original application-support location.

This development build is not Apple-notarized. The source is built locally rather than distributed as a precompiled binary. The app declares macOS 12.0 as its minimum system version; compatibility has not been independently verified across macOS versions.

See [Installation and troubleshooting](docs/INSTALLATION.md) and [Documentation](docs/DOCUMENTATION.md). The [changelog](CHANGELOG.md) records release history.

## Architecture

| Layer | Implementation |
| --- | --- |
| Native host | Swift, AppKit and WKWebView |
| Reading interface | HTML, CSS and JavaScript |
| Document ingestion | PDFKit and macOS textutil |
| Live narration | AVFoundation / AVSpeechSynthesizer |
| Audio export | macOS say and afconvert |
| Finder integration | Automator workflow and shell scripts |
| Storage | Local session JSON and web storage |

No required backend service. The standalone `src/index.html` supports browser-based pasted text and TXT reading; native document conversion, native voice controls and export require the macOS host.

## Repository structure

```text
src/          Native host, reader interface and app metadata
assets/       Application icons and screenshot
docs/         User, installation and technical documentation
scripts/      Build, installation and support scripts
workflows/    Finder Quick Action
tests/        Portable package checks
```

Root `.command` launchers are intentionally retained for convenience. Run the non-installing package preflight from any working directory using the full launcher path and `--check`. Developers may compile an app without installing it by running `bash scripts/build-app.sh /path/to/ọsịsọ.app` on a Mac with Apple Command Line Tools.

## Development status

Version **0.2.4** (repository packaging revision). The application source and Finder workflow are unchanged from the existing release. The reorganized package was checked on Linux; real macOS compilation, signing, launch and Finder behavior must still be verified on macOS. OCR, EPUB, MP3 export and iPhone support are planned rather than shipped. PDF extraction is text-based, not a facsimile of original page layouts.

The research motivation is not a claim that every RSVP speed preserves comprehension. In future AUSTERE Labs research, the trade-off between reading speed, comprehension and timely action will be investigated in isolated, confined and extreme environments.

## Copyright

© 2026 CKU. All rights reserved. No open-source license is included.
