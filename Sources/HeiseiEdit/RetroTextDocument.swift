import AppKit
import SwiftUI
import UniformTypeIdentifiers

extension UTType {
    static var heiseiPlainText: UTType { .plainText }
}

struct RetroTextDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.plainText, .rtf] }
    static var writableContentTypes: [UTType] { [.plainText, .rtf] }

    var text: String
    var rtfData: Data?

    init(text: String = "") {
        self.text = text
        rtfData = nil
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }

        if configuration.contentType.conforms(to: .rtf),
           let attributedText = try? NSAttributedString(
               data: data,
               options: [.documentType: NSAttributedString.DocumentType.rtf],
               documentAttributes: nil
           ) {
            text = attributedText.string
            rtfData = data
            return
        }

        // UTF-8 is the plain-text save format. These fallbacks make older Japanese text files
        // readable without complicating the MVP with a full encoding picker.
        if let decoded = String(data: data, encoding: .utf8) {
            text = decoded
        } else if let decoded = String(data: data, encoding: .shiftJIS) {
            text = decoded
        } else if let decoded = String(data: data, encoding: .japaneseEUC) {
            text = decoded
        } else {
            throw CocoaError(.fileReadInapplicableStringEncoding)
        }
        rtfData = nil
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        if configuration.contentType.conforms(to: .rtf) {
            if let rtfData {
                return FileWrapper(regularFileWithContents: rtfData)
            }

            let attributedText = NSAttributedString(
                string: text,
                attributes: [
                    .font: NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
                ]
            )
            let fullRange = NSRange(location: 0, length: attributedText.length)
            let data = try attributedText.data(
                from: fullRange,
                documentAttributes: [.documentType: NSAttributedString.DocumentType.rtf]
            )
            return FileWrapper(regularFileWithContents: data)
        }

        guard let data = text.data(using: .utf8) else {
            throw CocoaError(.fileWriteInapplicableStringEncoding)
        }
        return FileWrapper(regularFileWithContents: data)
    }
}
