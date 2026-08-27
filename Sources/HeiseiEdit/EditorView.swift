import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct EditorView: View {
    @Binding var document: RetroTextDocument
    @State private var selectedCharacterCount = 0
    @StateObject private var documentStatus = DocumentStatusModel()

    var body: some View {
        VStack(spacing: 0) {
            RetroTitleBar(
                fileName: documentStatus.fileName,
                saveState: documentStatus.saveState
            )
            RetroToolbar(
                isCurrentDocumentBlank: document.text.isEmpty,
                saveRequested: { documentStatus.markSaveRequested() }
            )
            editor
            StatusBar(text: document.text, selectedCharacterCount: selectedCharacterCount)
        }
        .padding(2)
        .background(RetroPalette.panel)
        .overlay {
            Rectangle().stroke(RetroPalette.ink, lineWidth: 2)
        }
        .background {
            DocumentStatusConnector(model: documentStatus)
                .frame(width: 0, height: 0)
        }
        .onChange(of: document.text) { oldValue, newValue in
            if oldValue != newValue { documentStatus.markModified() }
        }
        .onChange(of: document.rtfData) { oldValue, newValue in
            if oldValue != newValue { documentStatus.markModified() }
        }
    }

    private var editor: some View {
        RetroTextEditor(
            text: $document.text,
            rtfData: $document.rtfData,
            selectedCharacterCount: $selectedCharacterCount
        )
            .padding(2)
            .background(
                RetroInsetBorder()
            )
            .padding(.horizontal, 7)
            .padding(.bottom, 6)
    }
}

private struct RetroTitleBar: View {
    let fileName: String
    let saveState: DocumentSaveState

    var body: some View {
        ZStack {
            ClassicStripes()

            HStack {
                ClassicWindowButton(symbol: "xmark", help: "閉じる") {
                    NSApp.keyWindow?.performClose(nil)
                }
                ClassicWindowButton(symbol: "minus", help: "最小化") {
                    NSApp.keyWindow?.miniaturize(nil)
                }
                ClassicWindowButton(symbol: "square", help: "拡大／元に戻す") {
                    NSApp.keyWindow?.zoom(nil)
                }
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 5)

            HStack(spacing: 6) {
                if saveState == .modified {
                    Circle()
                        .fill(RetroPalette.ink)
                        .frame(width: 6, height: 6)
                } else if saveState == .savedRecently {
                    Image(systemName: "checkmark")
                        .font(.system(size: 9, weight: .black))
                }

                Text(fileName)
                    .fontWeight(.bold)

                Text("— \(saveState.label)")
                    .opacity(0.72)
            }
            .font(.system(size: 12, design: .monospaced))
            .foregroundStyle(RetroPalette.ink)
            .lineLimit(1)
            .frame(maxWidth: 360)
            .padding(.horizontal, 12)
            .background(RetroPalette.paper)
        }
        .frame(height: 29)
        .background(RetroPalette.paper)
        .overlay {
            Rectangle().stroke(RetroPalette.ink, lineWidth: 1)
        }
    }
}

private struct ClassicStripes: View {
    var body: some View {
        Canvas { context, size in
            var path = Path()
            var y: CGFloat = 3
            while y < size.height - 2 {
                path.move(to: CGPoint(x: 2, y: y))
                path.addLine(to: CGPoint(x: size.width - 2, y: y))
                y += 3
            }
            context.stroke(path, with: .color(RetroPalette.ink), lineWidth: 1)
        }
    }
}

private struct ClassicWindowButton: View {
    let symbol: String
    let help: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 8, weight: .black))
                .foregroundStyle(RetroPalette.ink)
                .frame(width: 15, height: 15)
                .background(RetroPalette.paper)
                .overlay { Rectangle().stroke(RetroPalette.ink, lineWidth: 1.5) }
        }
        .buttonStyle(.plain)
        .help(help)
    }
}

private struct RetroToolbar: View {
    let isCurrentDocumentBlank: Bool
    let saveRequested: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 4) {
                RetroButton("新規", systemImage: "doc.badge.plus") {
                    NSDocumentController.shared.newDocument(nil)
                }
                RetroButton("開く", systemImage: "folder") {
                    OpenDocumentAction.openReplacingBlankDocument(
                        isCurrentDocumentBlank: isCurrentDocumentBlank
                    )
                }
                RetroButton("保存", systemImage: "square.and.arrow.down") {
                    saveRequested()
                    NSApp.sendAction(#selector(NSDocument.save(_:)), to: nil, from: nil)
                }
                RetroButton("別名保存", systemImage: "doc.on.doc") {
                    saveRequested()
                    NSApp.sendAction(#selector(NSDocument.saveAs(_:)), to: nil, from: nil)
                }
            }
            .padding(4)
            .background {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(RetroPalette.paper.opacity(0.55))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(RetroPalette.ink.opacity(0.22), lineWidth: 1)
            }

            HStack(spacing: 3) {
                FormatButton(symbol: "textformat.size.smaller", help: "文字を小さく") {
                    RichTextActions.changeFontSize(by: -1)
                }
                FormatButton(symbol: "textformat.size.larger", help: "文字を大きく") {
                    RichTextActions.changeFontSize(by: 1)
                }
                FormatButton(symbol: "bold", help: "太字") {
                    RichTextActions.toggleBold()
                }
                FormatButton(symbol: "underline", help: "下線") {
                    RichTextActions.toggleUnderline()
                }
                FormatButton(symbol: "list.bullet", help: "箇条書き") {
                    RichTextActions.toggleBullets()
                }
            }
            .padding(4)
            .background {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(RetroPalette.paper.opacity(0.55))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(RetroPalette.ink.opacity(0.22), lineWidth: 1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 1) {
                Text("SimpleText Document")
                Text("TEXT / UTF-8")
            }
            .font(.system(size: 10, weight: .medium, design: .monospaced))
            .foregroundStyle(RetroPalette.ink)
        }
        .padding(.horizontal, 9)
        .frame(height: 62)
        .background(RetroPalette.panel)
        .overlay(alignment: .bottom) {
            Rectangle().fill(RetroPalette.ink).frame(height: 1)
        }
    }
}

enum DocumentSaveState: Equatable {
    case new
    case saved
    case modified
    case savedRecently

    var label: String {
        switch self {
        case .new: "新規"
        case .saved: "保存済み"
        case .modified: "未保存"
        case .savedRecently: "保存しました"
        }
    }
}

enum DocumentStatusPolicy {
    static func state(
        hasFileURL: Bool,
        isEdited: Bool,
        saveWasRequested: Bool
    ) -> DocumentSaveState {
        if isEdited { return .modified }
        if hasFileURL && saveWasRequested { return .savedRecently }
        return hasFileURL ? .saved : .new
    }
}

@MainActor
private final class DocumentStatusModel: ObservableObject {
    @Published private(set) var fileName = "名無しのファイル"
    @Published private(set) var saveState: DocumentSaveState = .new

    private weak var document: NSDocument?
    private var observations: [NSKeyValueObservation] = []
    private var saveWasRequested = false
    private var feedbackGeneration = 0
    private var saveMonitorGeneration = 0

    func attach(to newDocument: NSDocument) {
        guard document !== newDocument else { return }
        document = newDocument
        observations.removeAll()

        observations = [
            newDocument.observe(\.fileURL, options: [.initial, .new]) { [weak self] document, _ in
                Task { @MainActor in self?.refresh(from: document) }
            },
            newDocument.observe(\.isDocumentEdited, options: [.initial, .new]) { [weak self] document, _ in
                Task { @MainActor in self?.refresh(from: document) }
            }
        ]
    }

    func markSaveRequested() {
        if let currentDocument = currentDocument() {
            attach(to: currentDocument)
        }
        saveWasRequested = true
        saveMonitorGeneration += 1
        monitorSave(generation: saveMonitorGeneration, attempt: 0)
    }

    func markModified() {
        saveWasRequested = false
        saveMonitorGeneration += 1
        feedbackGeneration += 1
        if let currentDocument = currentDocument() {
            document = currentDocument
            fileName = currentDocument.fileURL?.lastPathComponent ?? "名無しのファイル"
        }
        saveState = .modified
    }

    private func refresh(from document: NSDocument) {
        fileName = document.fileURL?.lastPathComponent ?? "名無しのファイル"
        let state = DocumentStatusPolicy.state(
            hasFileURL: document.fileURL != nil,
            isEdited: document.isDocumentEdited,
            saveWasRequested: saveWasRequested
        )
        saveState = state

        guard state == .savedRecently else { return }
        saveWasRequested = false
        feedbackGeneration += 1
        let generation = feedbackGeneration
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self, weak document] in
            guard let self, let document, self.feedbackGeneration == generation else { return }
            self.refresh(from: document)
        }
    }

    private func monitorSave(generation: Int, attempt: Int) {
        guard attempt < 600 else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            guard let self, self.saveMonitorGeneration == generation else { return }
            guard let document = self.document ?? self.currentDocument() else {
                self.monitorSave(generation: generation, attempt: attempt + 1)
                return
            }

            self.document = document
            if document.fileURL != nil && !document.isDocumentEdited {
                self.refresh(from: document)
            } else {
                self.monitorSave(generation: generation, attempt: attempt + 1)
            }
        }
    }

    private func currentDocument() -> NSDocument? {
        (NSApp.keyWindow?.windowController?.document as? NSDocument)
            ?? NSDocumentController.shared.currentDocument
    }
}

private struct DocumentStatusConnector: NSViewRepresentable {
    let model: DocumentStatusModel

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        attachDocument(from: view)
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        attachDocument(from: nsView)
    }

    private func attachDocument(from view: NSView) {
        DispatchQueue.main.async { [weak view, weak model] in
            guard let document = view?.window?.windowController?.document as? NSDocument else { return }
            model?.attach(to: document)
        }
    }
}

enum BlankDocumentPolicy {
    static func shouldCloseOriginal(
        isUntitled: Bool,
        isBlank: Bool,
        isEdited: Bool,
        openedSuccessfully: Bool,
        isDifferentDocument: Bool
    ) -> Bool {
        isUntitled
            && isBlank
            && !isEdited
            && openedSuccessfully
            && isDifferentDocument
    }
}

@MainActor
private enum OpenDocumentAction {
    static func openReplacingBlankDocument(isCurrentDocumentBlank: Bool) {
        let controller = NSDocumentController.shared
        let originalDocument: NSDocument? =
            (NSApp.keyWindow?.windowController?.document as? NSDocument)
            ?? controller.currentDocument

        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.plainText, .rtf]

        let handleSelection: (NSApplication.ModalResponse) -> Void = { response in
            guard response == .OK, let url = panel.url else { return }

            controller.openDocument(withContentsOf: url, display: true) {
                openedDocument, _, error in
                if let error {
                    NSApp.presentError(error)
                    return
                }

                let shouldClose = BlankDocumentPolicy.shouldCloseOriginal(
                    isUntitled: originalDocument?.fileURL == nil,
                    isBlank: isCurrentDocumentBlank,
                    isEdited: originalDocument?.isDocumentEdited ?? true,
                    openedSuccessfully: openedDocument != nil,
                    isDifferentDocument: openedDocument !== originalDocument
                )
                if shouldClose {
                    originalDocument?.close()
                }
            }
        }

        if let window = NSApp.keyWindow {
            panel.beginSheetModal(for: window, completionHandler: handleSelection)
        } else {
            panel.begin(completionHandler: handleSelection)
        }
    }
}

private struct FormatButton: View {
    let symbol: String
    let help: String
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(RetroPalette.ink)
                .frame(width: 31, height: 39)
                .background(isHovering ? RetroPalette.ink.opacity(0.11) : Color.clear)
                .overlay {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .stroke(RetroPalette.ink.opacity(isHovering ? 0.62 : 0.28), lineWidth: 1)
                }
        }
        .buttonStyle(ClassicToolbarButtonStyle())
        .onHover { isHovering = $0 }
        .help(help)
    }
}

private struct RetroButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void
    @State private var isHovering = false

    init(_ title: String, systemImage: String, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: systemImage)
                    .font(.system(size: 17, weight: .medium))
                    .symbolRenderingMode(.monochrome)
                    .frame(height: 19)
                Text(title)
                    .lineLimit(1)
            }
            .font(.system(size: 10, weight: .medium, design: .monospaced))
            .foregroundStyle(RetroPalette.ink)
            .frame(width: title.count > 2 ? 62 : 48, height: 43)
            .background {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(isHovering ? RetroPalette.ink.opacity(0.11) : Color.clear)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .stroke(
                        RetroPalette.ink.opacity(isHovering ? 0.62 : 0.28),
                        lineWidth: 1
                    )
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(ClassicToolbarButtonStyle())
        .onHover { isHovering = $0 }
        .help(title)
    }
}

private struct ClassicToolbarButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(configuration.isPressed ? 0.72 : 1)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}

private struct StatusBar: View {
    let text: String
    let selectedCharacterCount: Int

    private var lineCount: Int {
        text.isEmpty ? 1 : text.reduce(into: 1) { count, character in
            if character == "\n" { count += 1 }
        }
    }

    private var characterCount: Int {
        text.reduce(into: 0) { count, character in
            if !character.isNewline { count += 1 }
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            statusCell("UTF-8")
                .frame(width: 72)
            statusCell("\(lineCount) 行")
                .frame(width: 72)
            statusCell("\(characterCount) 文字")
                .frame(width: 96)
            statusCell("選択 \(selectedCharacterCount) 文字")
                .frame(width: 112)
            Spacer()
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 10))
                .foregroundStyle(RetroPalette.ink)
                .padding(.trailing, 7)
        }
        .frame(height: 26)
        .padding(.horizontal, 5)
        .background(RetroPalette.panel)
    }

    private func statusCell(_ label: String) -> some View {
        Text(label)
            .font(.system(size: 10, weight: .medium, design: .monospaced))
            .foregroundStyle(RetroPalette.ink)
            .frame(maxWidth: .infinity, maxHeight: 19, alignment: .leading)
            .padding(.leading, 5)
            .background(RetroInsetBorder())
    }
}

private final class RetroPasteTextView: NSTextView {
    override func paste(_ sender: Any?) {
        pasteAsPlainText(sender)
    }
}

private struct RetroTextEditor: NSViewRepresentable {
    @Binding var text: String
    @Binding var rtfData: Data?
    @Binding var selectedCharacterCount: Int

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder
        scrollView.drawsBackground = true
        scrollView.backgroundColor = .textBackgroundColor

        let textView = RetroPasteTextView()
        textView.delegate = context.coordinator
        if let rtfData,
           let attributedText = try? NSAttributedString(
               data: rtfData,
               options: [.documentType: NSAttributedString.DocumentType.rtf],
               documentAttributes: nil
           ) {
            textView.textStorage?.setAttributedString(attributedText)
        } else {
            textView.string = text
            textView.font = NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
        }
        textView.textColor = .textColor
        textView.backgroundColor = .textBackgroundColor
        textView.isRichText = true
        textView.importsGraphics = false
        textView.allowsUndo = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainerInset = NSSize(width: 6, height: 6)
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.containerSize = NSSize(
            width: scrollView.contentSize.width,
            height: .greatestFiniteMagnitude
        )

        scrollView.documentView = textView

        DispatchQueue.main.async {
            textView.window?.makeFirstResponder(textView)
        }

        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.parent = self
        guard let textView = scrollView.documentView as? NSTextView else { return }

        scrollView.backgroundColor = .textBackgroundColor
        textView.backgroundColor = .textBackgroundColor

        // Never replace or move the selection while a Japanese IME composition
        // is active. AppKit can otherwise unmark text during layout with a stale
        // selected range and raise an NSRangeException.
        guard !textView.hasMarkedText() else { return }

        let currentLength = (textView.string as NSString).length
        let currentSelection = SelectionCounter.clampedRange(
            textView.selectedRange(),
            utf16Length: currentLength
        )
        if currentSelection != textView.selectedRange() {
            textView.setSelectedRange(currentSelection)
        }

        let isActivelyEditing = textView.window?.firstResponder === textView
        if textView.string != text && !isActivelyEditing {
            context.coordinator.isApplyingExternalText = true
            textView.string = text
            let safeSelection = SelectionCounter.clampedRange(
                currentSelection,
                utf16Length: (text as NSString).length
            )
            textView.setSelectedRange(safeSelection)
            context.coordinator.isApplyingExternalText = false
        }
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: RetroTextEditor
        var isApplyingExternalText = false

        init(parent: RetroTextEditor) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            guard !isApplyingExternalText else { return }
            parent.text = textView.string
            let fullRange = NSRange(location: 0, length: textView.attributedString().length)
            parent.rtfData = try? textView.attributedString().data(
                from: fullRange,
                documentAttributes: [.documentType: NSAttributedString.DocumentType.rtf]
            )
        }

        func textViewDidChangeSelection(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            let range = textView.selectedRange()
            let count = SelectionCounter.characterCount(
                in: textView.string,
                utf16Range: range
            )
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                if self.parent.selectedCharacterCount != count {
                    self.parent.selectedCharacterCount = count
                }
            }
        }
    }
}

enum BulletFormatter {
    static func toggledText(_ text: String) -> String {
        if text.isEmpty { return "• " }

        let lines = text.components(separatedBy: "\n")
        let contentLines = lines.filter { !$0.isEmpty }
        let shouldRemove = !contentLines.isEmpty && contentLines.allSatisfy { $0.hasPrefix("• ") }

        return lines.map { line in
            guard !line.isEmpty else { return line }
            if shouldRemove {
                return line.hasPrefix("• ") ? String(line.dropFirst(2)) : line
            }
            return line.hasPrefix("• ") ? line : "• " + line
        }.joined(separator: "\n")
    }
}

@MainActor
private enum RichTextActions {
    private static var textView: NSTextView? {
        NSApp.keyWindow?.firstResponder as? NSTextView
    }

    static func changeFontSize(by delta: CGFloat) {
        guard let textView else { return }
        applyFontChange(in: textView) { font in
            NSFontManager.shared.convert(font, toSize: min(72, max(8, font.pointSize + delta)))
        }
    }

    static func toggleBold() {
        guard let textView else { return }
        let range = textView.selectedRange()
        let manager = NSFontManager.shared
        let shouldRemove = allFonts(in: textView, range: range) {
            manager.traits(of: $0).contains(.boldFontMask)
        }
        applyFontChange(in: textView) { font in
            shouldRemove
                ? manager.convert(font, toNotHaveTrait: .boldFontMask)
                : manager.convert(font, toHaveTrait: .boldFontMask)
        }
    }

    static func toggleUnderline() {
        guard let textView else { return }
        let range = textView.selectedRange()
        if range.length == 0 {
            var attributes = textView.typingAttributes
            let isUnderlined = (attributes[.underlineStyle] as? Int ?? 0) != 0
            attributes[.underlineStyle] = isUnderlined ? 0 : NSUnderlineStyle.single.rawValue
            textView.typingAttributes = attributes
            return
        }

        let storage = textView.textStorage!
        var allUnderlined = true
        storage.enumerateAttribute(.underlineStyle, in: range) { value, _, _ in
            if (value as? Int ?? 0) == 0 { allUnderlined = false }
        }
        storage.addAttribute(
            .underlineStyle,
            value: allUnderlined ? 0 : NSUnderlineStyle.single.rawValue,
            range: range
        )
        textView.didChangeText()
    }

    static func toggleBullets() {
        guard let textView else { return }
        let source = textView.string as NSString
        let paragraphRange = source.paragraphRange(for: textView.selectedRange())
        let original = source.substring(with: paragraphRange)
        let replacement = BulletFormatter.toggledText(original)
        textView.insertText(replacement, replacementRange: paragraphRange)
        textView.setSelectedRange(NSRange(location: paragraphRange.location, length: (replacement as NSString).length))
    }

    private static func applyFontChange(
        in textView: NSTextView,
        transform: (NSFont) -> NSFont
    ) {
        let range = textView.selectedRange()
        if range.length == 0 {
            var attributes = textView.typingAttributes
            let font = attributes[.font] as? NSFont
                ?? textView.font
                ?? NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
            attributes[.font] = transform(font)
            textView.typingAttributes = attributes
            return
        }

        let storage = textView.textStorage!
        storage.beginEditing()
        storage.enumerateAttribute(.font, in: range) { value, subrange, _ in
            let font = value as? NSFont
                ?? NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
            storage.addAttribute(.font, value: transform(font), range: subrange)
        }
        storage.endEditing()
        textView.didChangeText()
    }

    private static func allFonts(
        in textView: NSTextView,
        range: NSRange,
        satisfy predicate: (NSFont) -> Bool
    ) -> Bool {
        if range.length == 0 {
            let font = textView.typingAttributes[.font] as? NSFont
                ?? textView.font
                ?? NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
            return predicate(font)
        }

        var result = true
        textView.textStorage?.enumerateAttribute(.font, in: range) { value, _, _ in
            let font = value as? NSFont
                ?? NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
            if !predicate(font) { result = false }
        }
        return result
    }
}

enum SelectionCounter {
    static func clampedRange(_ range: NSRange, utf16Length: Int) -> NSRange {
        guard range.location != NSNotFound else {
            return NSRange(location: 0, length: 0)
        }

        let location = min(range.location, utf16Length)
        let availableLength = max(0, utf16Length - location)
        return NSRange(location: location, length: min(range.length, availableLength))
    }

    static func characterCount(in text: String, utf16Range: NSRange) -> Int {
        guard let range = Range(utf16Range, in: text) else { return 0 }
        return text[range].reduce(into: 0) { count, character in
            if !character.isNewline { count += 1 }
        }
    }
}

private enum RetroPalette {
    static let ink = Color(nsColor: .labelColor)
    static let paper = Color(nsColor: .textBackgroundColor)
    static let panel = Color(nsColor: .windowBackgroundColor)
    static let button = Color(nsColor: .controlBackgroundColor)
}

private struct RetroInsetBorder: View {
    var body: some View {
        ZStack {
            Rectangle().stroke(RetroPalette.ink, lineWidth: 1)
            Rectangle().stroke(RetroPalette.ink, lineWidth: 1).padding(2)
        }
    }
}
