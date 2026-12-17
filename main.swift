import Cocoa
import WebKit
import PDFKit
import AVFoundation

private extension String { var nilIfEmpty: String? { isEmpty ? nil : self } }

final class Reader: NSObject, NSApplicationDelegate, WKScriptMessageHandler, WKNavigationDelegate, AVSpeechSynthesizerDelegate {
    // The speech engine owns the narration clock. A generation ID rejects callbacks
    // from an utterance that was canceled by a seek, pause, voice or rate change.
    private var speech = AVSpeechSynthesizer()
    private var speechGeneration = -1
    private var speechWords: [String] = []
    private var speechStart = 0
    private var speechCursor = 0
    private var speechChunkStart = 0
    private var speechOffsets: [Int] = []
    private var currentUtterance: AVSpeechUtterance?
    private var speechRate: Float = AVSpeechUtteranceDefaultSpeechRate
    private var speechVoice: AVSpeechSynthesisVoice?
    private var exportBusy = false
    private func audioEvent(_ type: String, extra: [String: Any] = [:]) {
        var payload = extra; payload["type"] = type; payload["generation"] = speechGeneration
        send("nativeAudioEvent", payload)
    }
    private func stopSpeech() {
        currentUtterance = nil
        speechWords.removeAll(); speechOffsets.removeAll()
        speech.stopSpeaking(at: .immediate)
    }
    private func rateMultiplier(_ value: Any?) -> Double {
        let raw = (value as? NSNumber)?.doubleValue ?? 1
        return raw.isFinite ? min(2.5, max(0.5, raw)) : 1
    }
    private func startSpeech(_ body: [String: Any]) {
        stopSpeech()
        guard let generation = body["generation"] as? Int, let start = body["start"] as? Int, let words = body["words"] as? [String], !words.isEmpty else { return }
        speechGeneration = generation; speechStart = start; speechWords = words; speechCursor = 0
        let rate = rateMultiplier(body["rate"])
        speechRate = min(AVSpeechUtteranceMaximumSpeechRate, max(AVSpeechUtteranceMinimumSpeechRate, AVSpeechUtteranceDefaultSpeechRate * Float(rate)))
        let id = body["voice"] as? String ?? ""
        speechVoice = id.isEmpty ? nil : AVSpeechSynthesisVoice(identifier: id)
        if !id.isEmpty && speechVoice == nil { audioEvent("error", extra: ["message": "Selected voice is unavailable. Choose System default or another installed voice."]); stopSpeech(); return }
        speakNextChunk()
    }
    private func speakNextChunk() {
        guard speechCursor < speechWords.count else { audioEvent("finished"); stopSpeech(); return }
        speechChunkStart = speechCursor
        // Prefer sentence boundaries near the end of each chunk, avoiding very long utterances.
        var end = min(speechWords.count, speechCursor + 180)
        if end < speechWords.count {
            let lower = min(end - 1, speechCursor + 100)
            if lower < end { for i in stride(from: end - 1, through: lower, by: -1) { if speechWords[i].range(of: #"[.!?][\"'’”\)\]]*$"#, options: .regularExpression) != nil { end = i + 1; break } } }
        }
        let words = speechWords[speechCursor..<end]
        var offset = 0; speechOffsets = []
        for word in words { speechOffsets.append(offset); offset += word.utf16.count + 1 }
        let utterance = AVSpeechUtterance(string: words.joined(separator: " "))
        utterance.rate = speechRate; utterance.voice = speechVoice
        currentUtterance = utterance; speechCursor = end
        speech.speak(utterance)
    }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, willSpeakRangeOfSpeechString characterRange: NSRange, utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self, self.currentUtterance === utterance, !self.speechOffsets.isEmpty else { return }
            var low = 0, high = self.speechOffsets.count
            while low < high { let mid = (low + high) / 2; if self.speechOffsets[mid] <= characterRange.location { low = mid + 1 } else { high = mid } }
            self.audioEvent("word", extra: ["index": self.speechStart + self.speechChunkStart + max(0, low - 1)])
        }
    }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self, self.currentUtterance === utterance else { return }
            self.currentUtterance = nil; self.speakNextChunk()
        }
    }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self, self.currentUtterance === utterance else { return }
            self.currentUtterance = nil; self.audioEvent("error", extra: ["message": "Narration was interrupted."]); self.stopSpeech()
        }
    }
    private func sendVoices() {
        let voices = AVSpeechSynthesisVoice.speechVoices().sorted { ($0.language, $0.name) < ($1.language, $1.name) }
        send("nativeVoices", ["voices": voices.map { ["id": $0.identifier, "name": $0.name, "language": $0.language] }])
    }
    private func exportAudio(_ body: [String: Any]) {
        guard !exportBusy, let text = body["text"] as? String, !text.isEmpty else { send("nativeExport", ["type": "error", "message": "No text to export, or an export is already running."]); return }
        let format = (body["format"] as? String == "m4a") ? "m4a" : "aiff"
        let rate = Int((180 * rateMultiplier(body["rate"])).rounded())
        let voiceID = body["voice"] as? String ?? ""
        let voiceName = voiceID.isEmpty ? nil : AVSpeechSynthesisVoice(identifier: voiceID)?.name
        if !voiceID.isEmpty && voiceName == nil { send("nativeExport", ["type": "error", "message": "The selected voice is unavailable."]); return }
        let baseName = ((body["name"] as? String ?? "Document") as NSString).deletingPathExtension
        exportBusy = true
        let panel = NSSavePanel(); panel.allowedFileTypes = [format]; panel.nameFieldStringValue = baseName + "." + format
        panel.begin { [weak self] result in
            guard let self = self else { return }
            guard result == .OK, let url = panel.url else { self.exportBusy = false; self.send("nativeExport", ["type": "cancelled", "message": "Export cancelled."]); return }
            self.send("nativeExport", ["type": "working", "message": "Generating audio… Keep Speed Reader open until export finishes."])
            DispatchQueue.global(qos: .utility).async { [weak self] in
                let fm = FileManager.default
                let tmp = fm.temporaryDirectory.appendingPathComponent("SpeedReader-" + UUID().uuidString, isDirectory: true)
                defer { try? fm.removeItem(at: tmp) }
                func run(_ executable: String, _ args: [String]) throws {
                    let process = Process(); process.executableURL = URL(fileURLWithPath: executable); process.arguments = args
                    let errors = Pipe(); process.standardError = errors; process.standardOutput = FileHandle.nullDevice
                    try process.run(); let data = errors.fileHandleForReading.readDataToEndOfFile(); process.waitUntilExit()
                    guard process.terminationStatus == 0 else { throw NSError(domain: "Speed Reader", code: 4, userInfo: [NSLocalizedDescriptionKey: String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty ?? "Audio conversion failed. Try System default voice."]) }
                }
                do {
                    try fm.createDirectory(at: tmp, withIntermediateDirectories: true, attributes: nil)
                    let input = tmp.appendingPathComponent("input.txt"), aiff = tmp.appendingPathComponent("output.aiff")
                    try text.write(to: input, atomically: true, encoding: .utf8)
                    var args = ["-r", String(rate), "-f", input.path, "-o", aiff.path]
                    if let voice = voiceName { args += ["-v", voice] }
                    try run("/usr/bin/say", args)
                    var output = aiff
                    if format == "m4a" { output = tmp.appendingPathComponent("output.m4a"); try run("/usr/bin/afconvert", ["-f", "m4af", "-d", "aac", aiff.path, output.path]) }
                    // Save only a completed file; atomic write avoids leaving an incomplete result.
                    let data = try Data(contentsOf: output, options: .mappedIfSafe); try data.write(to: url, options: .atomic)
                    DispatchQueue.main.async { self?.exportBusy = false; self?.send("nativeExport", ["type": "done", "message": "Saved " + url.lastPathComponent]) }
                } catch { DispatchQueue.main.async { self?.exportBusy = false; self?.send("nativeExport", ["type": "error", "message": error.localizedDescription]) } }
            }
        }
    }
    private var window: NSWindow!
    private var web: WKWebView!
    private var pending: [[String: Any]] = []
    private var ready = false
    private var pendingURL: URL?
    private var importGeneration = 0
    private var pendingError: String?
    private var sessionURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("Speed Reader", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true, attributes: nil)
        return dir.appendingPathComponent("session.json")
    }
    func applicationDidFinishLaunching(_ notification: Notification) {
        speech.delegate = self
        let config = WKWebViewConfiguration()
        config.userContentController.add(self, name: "reader")
        web = WKWebView(frame: .zero, configuration: config)
        web.navigationDelegate = self
        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 880, height: 800), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        window.title = "Speed Reader"
        window.minSize = NSSize(width: 480, height: 570)
        window.isReleasedWhenClosed = false
        window.contentView = web
        let menu = NSMenu(), root = NSMenuItem(), sub = NSMenu()
        menu.addItem(root); root.submenu = sub
        let open = NSMenuItem(title: "Open Document…", action: #selector(chooseDocument), keyEquivalent: "o")
        open.target = self; sub.addItem(open); sub.addItem(.separator())
        sub.addItem(NSMenuItem(title: "Quit Speed Reader", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        // Route editing commands to the focused WebKit text editor via the responder chain.
        let editRoot = NSMenuItem(title: "Edit", action: nil, keyEquivalent: "")
        let edit = NSMenu(title: "Edit")
        for (title, selector, key) in [("Undo", "undo:", "z"), ("Cut", "cut:", "x"), ("Copy", "copy:", "c"), ("Paste", "paste:", "v"), ("Select All", "selectAll:", "a")] {
            let item = NSMenuItem(title: title, action: NSSelectorFromString(selector), keyEquivalent: key)
            item.keyEquivalentModifierMask = [.command]
            edit.addItem(item)
        }
        editRoot.submenu = edit; menu.addItem(editRoot)
        NSApplication.shared.mainMenu = menu
        window.center(); window.makeKeyAndOrderFront(nil)
        NSApplication.shared.activate(ignoringOtherApps: true)
        guard let url = Bundle.main.url(forResource: "index", withExtension: "html") else {
            let alert = NSAlert(); alert.messageText = "Speed Reader resources are missing."; alert.runModal(); NSApp.terminate(nil); return
        }
        web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
    }
    func application(_ application: NSApplication, open urls: [URL]) {
        guard let url = urls.first(where: { $0.isFileURL && ["pdf", "docx", "doc", "rtf", "txt"].contains($0.pathExtension.lowercased()) }) else {
            if ready { send("nativeError", ["message": "Choose a PDF, Word, RTF or TXT file."]) }
            else { pendingError = "Choose a PDF, Word, RTF or TXT file." }
            return
        }
        if ready { window.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true); importDocument(url) }
        else { pendingURL = url }
    }
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        if exportBusy {
            let alert = NSAlert(); alert.messageText = "Audio export is in progress."; alert.informativeText = "Quitting may interrupt the export."; alert.addButton(withTitle: "Keep Open"); alert.addButton(withTitle: "Quit Anyway")
            if alert.runModal() == .alertFirstButtonReturn { return .terminateCancel }
        }
        stopSpeech()
        return .terminateNow
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        // JavaScript sends uiReady after session restoration. External documents take precedence.
    }
    private func finishStartup() {
        guard !ready else { return }
        ready = true
        if let message = pendingError { send("nativeError", ["message": message]); pendingError = nil }
        if let url = pendingURL { pendingURL = nil; pending.removeAll(); importDocument(url) }
        else { for payload in pending { send("nativeImport", payload) }; pending.removeAll() }
    }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) { NSLog("Navigation error: %@", error.localizedDescription) }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) { NSLog("Navigation error: %@", error.localizedDescription) }
    private func send(_ method: String, _ payload: Any) {
        guard let data = try? JSONSerialization.data(withJSONObject: payload), let json = String(data: data, encoding: .utf8) else { return }
        let safe = json.replacingOccurrences(of: "\u{2028}", with: "\\u2028").replacingOccurrences(of: "\u{2029}", with: "\\u2029")
        web.evaluateJavaScript("window.\(method)(\(safe));") { _, error in if let error = error { NSLog("Bridge: %@", error.localizedDescription) } }
    }
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String: Any], let action = body["action"] as? String else { return }
        switch action {
        case "audioStart": if let data = body["data"] as? [String: Any] { startSpeech(data) }
        case "audioStop": stopSpeech()
        case "audioVoices": sendVoices()
        case "audioExport": if let data = body["data"] as? [String: Any] { exportAudio(data) }
        case "import": chooseDocument()
        case "clipboard":
            if let text = NSPasteboard.general.string(forType: .string), !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                send("nativeClipboard", ["text": text])
            } else {
                send("nativeClipboard", ["error": "No text found on the clipboard. Copy some text first."])
            }
        case "save": if let data = body["data"] as? String { do { try data.write(to: sessionURL, atomically: true, encoding: .utf8) } catch { NSLog("Save: %@", error.localizedDescription) } }
        case "restore": if let data = try? Data(contentsOf: sessionURL), let obj = try? JSONSerialization.jsonObject(with: data) { send("nativeRestore", obj) } else { send("nativeRestore", [:] as [String: Any]) }
        case "uiReady": finishStartup()
        default: break
        }
    }
    @objc private func chooseDocument() {
        let panel = NSOpenPanel(); panel.allowsMultipleSelection = false; panel.canChooseDirectories = false
        panel.allowedFileTypes = ["pdf", "docx", "doc", "rtf", "txt"]
        panel.begin { [weak self] response in if response == .OK, let url = panel.url { self?.importDocument(url) } }
    }
    private func importDocument(_ url: URL) {
        importGeneration += 1; let generation = importGeneration
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            do {
                let ext = url.pathExtension.lowercased()
                var pages: [String] = []
                if ext == "pdf" {
                    guard let pdf = PDFDocument(url: url), !pdf.isLocked else { throw NSError(domain: "Speed Reader", code: 1, userInfo: [NSLocalizedDescriptionKey: "The PDF could not be opened or is password protected."]) }
                    pages = (0..<pdf.pageCount).map { pdf.page(at: $0)?.string ?? "" }
                } else if ["docx", "doc", "rtf", "txt"].contains(ext) {
                    let task = Process(); task.executableURL = URL(fileURLWithPath: "/usr/bin/textutil")
                    task.arguments = ["-convert", "txt", "-stdout", "-encoding", "UTF-8", url.path]
                    let pipe = Pipe(); task.standardOutput = pipe; task.standardError = FileHandle.nullDevice
                    try task.run(); let data = pipe.fileHandleForReading.readDataToEndOfFile(); task.waitUntilExit()
                    guard task.terminationStatus == 0, let text = String(data: data, encoding: .utf8) else { throw NSError(domain: "Speed Reader", code: 2, userInfo: [NSLocalizedDescriptionKey: "The document could not be converted to text."]) }
                    pages = [text]
                }
                guard pages.contains(where: { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) else { throw NSError(domain: "Speed Reader", code: 3, userInfo: [NSLocalizedDescriptionKey: "No readable text found. Scanned PDFs require OCR, which is not supported yet."]) }
                let payload: [String: Any] = ["name": url.lastPathComponent, "format": ext, "pages": pages]
                DispatchQueue.main.async { guard let self = self, self.importGeneration == generation else { return }; if self.ready { self.send("nativeImport", payload) } else { self.pending.append(payload) } }
            } catch { DispatchQueue.main.async { guard let self = self, self.importGeneration == generation else { return }; self.send("nativeError", ["message": error.localizedDescription]) } }
        }
    }
}
let app = NSApplication.shared
let delegate = Reader()
app.setActivationPolicy(.regular)
app.delegate = delegate
app.run()
