import Foundation
import Testing
@testable import HeiseiEdit

@Test func emptyDocumentStartsBlank() {
    let document = RetroTextDocument()
    #expect(document.text.isEmpty)
}

@Test func documentAcceptsJapaneseText() {
    let document = RetroTextDocument(text: "平成エディタ\nこんにちは")
    #expect(document.text.count == 12)
}

@Test func selectionCountsCharactersInsteadOfUTF16Units() {
    let text = "A😀漢字"
    let emojiRange = NSRange(location: 1, length: 2)
    #expect(
        SelectionCounter.characterCount(in: text, utf16Range: emojiRange) == 1
    )
}

@Test func selectionCharacterCountExcludesLineBreaks() {
    let text = "一行目\n二行目\r\n三行目"
    let fullRange = NSRange(location: 0, length: (text as NSString).length)
    #expect(SelectionCounter.characterCount(in: text, utf16Range: fullRange) == 9)
}

@Test func restoredSelectionIsClampedToEmptyDocument() {
    let restoredRange = NSRange(location: 24, length: 8)
    #expect(
        SelectionCounter.clampedRange(restoredRange, utf16Length: 0)
            == NSRange(location: 0, length: 0)
    )
}

@Test func bulletFormatterAddsAndRemovesBullets() {
    let original = "一つ目\n二つ目"
    let bulleted = BulletFormatter.toggledText(original)
    #expect(bulleted == "• 一つ目\n• 二つ目")
    #expect(BulletFormatter.toggledText(bulleted) == original)
}

@Test func bulletFormatterStartsAnEmptyList() {
    #expect(BulletFormatter.toggledText("") == "• ")
}

@Test func blankUntitledDocumentClosesAfterSuccessfulOpen() {
    #expect(BlankDocumentPolicy.shouldCloseOriginal(
        isUntitled: true,
        isBlank: true,
        isEdited: false,
        openedSuccessfully: true,
        isDifferentDocument: true
    ))
}

@Test func typedDocumentStaysOpen() {
    #expect(!BlankDocumentPolicy.shouldCloseOriginal(
        isUntitled: true,
        isBlank: false,
        isEdited: true,
        openedSuccessfully: true,
        isDifferentDocument: true
    ))
}

@Test func blankDocumentStaysOpenWhenPickerIsCancelled() {
    #expect(!BlankDocumentPolicy.shouldCloseOriginal(
        isUntitled: true,
        isBlank: true,
        isEdited: false,
        openedSuccessfully: false,
        isDifferentDocument: true
    ))
}

@Test func editedDocumentShowsUnsavedState() {
    #expect(DocumentStatusPolicy.state(
        hasFileURL: true,
        isEdited: true,
        saveWasRequested: false
    ) == .modified)
}

@Test func completedSaveShowsFeedback() {
    #expect(DocumentStatusPolicy.state(
        hasFileURL: true,
        isEdited: false,
        saveWasRequested: true
    ) == .savedRecently)
}

@Test func untitledDocumentShowsNewState() {
    #expect(DocumentStatusPolicy.state(
        hasFileURL: false,
        isEdited: false,
        saveWasRequested: false
    ) == .new)
}
