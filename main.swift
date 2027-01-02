import Cocoa
import WebKit
import PDFKit

final class Reader: NSObject, NSApplicationDelegate, WKScriptMessageHandler, WKNavigationDelegate {
    private var window: NSWindow!
    private var web: WKWebView!
    private var pending: [[String: Any]] = []
    private var ready = false
    private var sessionURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("Speed Reader", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true, attributes: nil)
        return dir.appendingPathComponent("session.json")
    }
    func applicationDidFinishLaunching(_ notification: Notification) {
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
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        ready = true
        for payload in pending { send("nativeImport", payload) }; pending.removeAll()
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
        case "import": chooseDocument()
        case "clipboard":
            if let text = NSPasteboard.general.string(forType: .string), !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                send("nativeClipboard", ["text": text])
            } else {
                send("nativeClipboard", ["error": "No text found on the clipboard. Copy some text first."])
            }
        case "save": if let data = body["data"] as? String { do { try data.write(to: sessionURL, atomically: true, encoding: .utf8) } catch { NSLog("Save: %@", error.localizedDescription) } }
        case "restore": if let data = try? Data(contentsOf: sessionURL), let obj = try? JSONSerialization.jsonObject(with: data) { send("nativeRestore", obj) }
        default: break
        }
    }
    @objc private func chooseDocument() {
        let panel = NSOpenPanel(); panel.allowsMultipleSelection = false; panel.canChooseDirectories = false
        panel.allowedFileTypes = ["pdf", "docx", "doc", "rtf", "txt"]
        panel.begin { [weak self] response in if response == .OK, let url = panel.url { self?.importDocument(url) } }
    }
    private func importDocument(_ url: URL) {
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
                DispatchQueue.main.async { guard let self = self else { return }; if self.ready { self.send("nativeImport", payload) } else { self.pending.append(payload) } }
            } catch { DispatchQueue.main.async { self?.send("nativeError", ["message": error.localizedDescription]) } }
        }
    }
}
let app = NSApplication.shared
let delegate = Reader()
app.setActivationPolicy(.regular)
app.delegate = delegate
app.run()
