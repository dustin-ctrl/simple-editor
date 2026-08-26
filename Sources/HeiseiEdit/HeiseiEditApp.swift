import SwiftUI

@main
struct HeiseiEditApp: App {
    @NSApplicationDelegateAdaptor(SimpleEditorAppDelegate.self) private var appDelegate

    var body: some Scene {
        DocumentGroup(newDocument: RetroTextDocument()) { file in
            EditorView(document: file.$document)
                .frame(minWidth: 620, minHeight: 420)
                .background(WindowConfigurator())
        }
        .commands {
            CommandGroup(after: .saveItem) {
                Divider()
                Button("UTF-8テキストについて") {
                    NSApp.orderFrontStandardAboutPanel(options: [
                        .applicationName: "Simple Editor",
                        .applicationVersion: "2.7 Save Status Fix",
                        .credits: NSAttributedString(string: "軽く、素朴に、プレーンテキスト。")
                    ])
                }
            }
        }
    }
}

@MainActor
final class SimpleEditorAppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldOpenUntitledFile(_ sender: NSApplication) -> Bool {
        true
    }

    func applicationOpenUntitledFile(_ sender: NSApplication) -> Bool {
        DispatchQueue.main.async { [weak self] in
            self?.openDocumentIfNeeded()
        }
        return true
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        if let iconURL = Bundle.main.url(forResource: "AppIcon", withExtension: "icns"),
           let icon = NSImage(contentsOf: iconURL) {
            NSApp.applicationIconImage = icon
        }

        // DocumentGroup finishes installing its document controller just after
        // launch. Defer slightly so the initial untitled document is reliable.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            self?.openDocumentIfNeeded()
        }
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        guard urls.contains(where: {
            $0.scheme == "simple-editor" && $0.host == "new"
        }) else { return }

        application.activate(ignoringOtherApps: true)
        NSDocumentController.shared.newDocument(nil)
    }

    func applicationShouldHandleReopen(
        _ sender: NSApplication,
        hasVisibleWindows flag: Bool
    ) -> Bool {
        guard !flag else { return true }

        DispatchQueue.main.async {
            if NSDocumentController.shared.documents.isEmpty {
                NSDocumentController.shared.newDocument(nil)
            } else {
                NSDocumentController.shared.documents.first?.showWindows()
            }
        }
        return true
    }

    private func openDocumentIfNeeded() {
        if NSDocumentController.shared.documents.isEmpty {
            NSDocumentController.shared.newDocument(nil)
        }
    }
}

private struct WindowConfigurator: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            guard let window = view.window else { return }
            window.title = "Simple Editor"
            window.minSize = NSSize(width: 620, height: 420)
            window.setContentSize(NSSize(width: 820, height: 580))
            window.isReleasedWhenClosed = false
            window.titleVisibility = .hidden
            window.titlebarAppearsTransparent = true
            window.styleMask.insert(.fullSizeContentView)
            window.standardWindowButton(.closeButton)?.isHidden = true
            window.standardWindowButton(.miniaturizeButton)?.isHidden = true
            window.standardWindowButton(.zoomButton)?.isHidden = true
            window.isMovableByWindowBackground = true
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}
