import XCTest

final class VocabularyPhotoFlowTests: XCTestCase {
    @MainActor
    func testImportSelectEditPersistAndDeletePersonalWord() throws {
        let app = XCUIApplication()
        app.launchEnvironment["STUDY_TEST_DEFAULTS"] = "VocabularyPhotoFlowTests.\(UUID().uuidString)"
        app.launch()

        try openPersonalWords(in: app)
        XCTAssertTrue(element("vocabulary-empty", in: app).waitForExistence(timeout: 5))
        try reveal("vocabulary-photo-import", in: app).tap()
        try reveal("photo-library-picker", in: app).tap()
        try chooseNewestPhoto(in: app)

        let firstHebrew = field("photo-draft-hebrew-1", in: app)
        let secondHebrew = field("photo-draft-hebrew-2", in: app)
        XCTAssertTrue(firstHebrew.waitForExistence(timeout: 20), "The seeded Hebrew photo did not reach review")
        XCTAssertTrue(secondHebrew.waitForExistence(timeout: 5))
        let first = try XCTUnwrap(firstHebrew.value as? String)
        let second = try XCTUnwrap(secondHebrew.value as? String)
        let fixtureWords = ["שלום", "מלך"]
        XCTAssertEqual(Set([letters(in: first), letters(in: second)]), Set(fixtureWords))

        try reveal("photo-candidate-2", in: app).tap()
        let meaning = field("photo-draft-meaning-1", in: app)
        try replace(meaning, with: "Photo gloss", in: app)
        let keyboardDone = element("photo-keyboard-done", in: app)
        if keyboardDone.isHittable { keyboardDone.tap() }
        try reveal("photo-add-selected", in: app).tap()

        let row = try personalRow(in: app)
        let rowID = row.identifier
        XCTAssertTrue(row.label.contains("Photo gloss"))
        XCTAssertTrue(letters(in: row.label).contains(letters(in: first)))
        XCTAssertFalse(letters(in: row.label).contains(letters(in: second)))
        let wordID = String(rowID.dropFirst("vocabulary-row-".count))

        try reveal("vocabulary-mine-edit-\(wordID)", in: app).tap()
        let editHebrew = field("vocabulary-edit-hebrew", in: app)
        let editMeaning = field("vocabulary-edit-meaning", in: app)
        XCTAssertTrue(editHebrew.waitForExistence(timeout: 5))
        XCTAssertEqual(letters(in: editHebrew.value as? String ?? ""), letters(in: first))
        let oldMeaning = try XCTUnwrap(editMeaning.value as? String)
        XCTAssertEqual(oldMeaning, "Photo gloss")
        try replace(editMeaning, with: "Updated gloss", in: app)
        try reveal("vocabulary-edit-save", in: app).tap()
        XCTAssertTrue(element(rowID, in: app).waitForExistence(timeout: 5))
        XCTAssertTrue(element(rowID, in: app).label.contains("Updated gloss"))

        app.terminate()
        app.launch()
        try openPersonalWords(in: app)
        let persisted = element(rowID, in: app)
        XCTAssertTrue(persisted.waitForExistence(timeout: 5))
        XCTAssertTrue(persisted.label.contains("Updated gloss"))

        try reveal("vocabulary-mine-delete-\(wordID)", in: app).tap()
        let dialog = app.alerts.firstMatch
        XCTAssertTrue(dialog.waitForExistence(timeout: 5))
        dialog.buttons["취소"].tap()
        XCTAssertTrue(dialog.waitForNonExistence(timeout: 5))
        XCTAssertTrue(persisted.exists)

        try reveal("vocabulary-mine-delete-\(wordID)", in: app).tap()
        XCTAssertTrue(dialog.waitForExistence(timeout: 5))
        let confirm = dialog.buttons.matching(NSPredicate(
            format: "identifier == %@ OR label == %@", "vocabulary-delete-confirm", "삭제"
        )).firstMatch
        _ = try XCTUnwrap(confirm.waitForExistence(timeout: 5) ? confirm : nil, dialog.debugDescription)
        confirm.tap()
        XCTAssertTrue(element("vocabulary-empty", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(persisted.exists)

        app.terminate()
        app.launch()
        try openPersonalWords(in: app)
        XCTAssertTrue(element("vocabulary-empty", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(element(rowID, in: app).exists)
    }

    @MainActor
    private func openPersonalWords(in app: XCUIApplication) throws {
        try reveal("vocabulary-link", in: app).tap()
        try reveal("vocabulary-filter-mine", in: app).tap()
    }

    @MainActor
    private func chooseNewestPhoto(in app: XCUIApplication) throws {
        // The test harness seeds its synthetic fixture as the newest item before the suite.
        let firstPhoto = app.images.matching(identifier: "PXGGridLayout-Info").firstMatch
        guard firstPhoto.waitForExistence(timeout: 5) else {
            XCTFail("The Photos picker did not expose the seeded fixture.")
            return
        }
        if firstPhoto.isHittable {
            firstPhoto.tap()
        } else {
            // The separate Photos view can expose its frames without marking thumbnails hittable.
            let frame = firstPhoto.frame
            app.coordinate(withNormalizedOffset: .zero)
                .withOffset(CGVector(dx: frame.midX - app.frame.minX, dy: frame.midY - app.frame.minY))
                .tap()
        }
    }

    @MainActor
    private func replace(_ input: XCUIElement, with value: String, in app: XCUIApplication) throws {
        let previous = input.value as? String ?? ""
        try reveal(input, in: app).tap()
        if !previous.isEmpty && previous != input.placeholderValue {
            input.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: previous.count))
        }
        input.typeText(value)
    }

    @MainActor
    private func personalRow(in app: XCUIApplication) throws -> XCUIElement {
        let personalRows = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH %@", "vocabulary-row-personal-"))
        let row = personalRows.firstMatch
        _ = try XCTUnwrap(row.waitForExistence(timeout: 8) ? row : nil, "The selected Hebrew word was not saved")
        XCTAssertEqual(personalRows.count, 1)
        return row
    }

    private func letters(in string: String) -> String {
        String(String.UnicodeScalarView(string.unicodeScalars.filter { (0x05D0...0x05EA).contains($0.value) }))
    }

    @MainActor
    private func element(_ id: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    @MainActor
    private func field(_ id: String, in app: XCUIApplication) -> XCUIElement {
        app.textFields.matching(identifier: id).firstMatch
    }

    @MainActor
    private func reveal(_ id: String, in app: XCUIApplication) throws -> XCUIElement {
        try reveal(element(id, in: app), in: app)
    }

    @MainActor
    private func reveal(_ target: XCUIElement, in app: XCUIApplication) throws -> XCUIElement {
        for _ in 0..<4 where !target.isHittable {
            app.swipeUp()
        }
        for _ in 0..<5 where !target.isHittable {
            app.swipeDown()
        }
        return try XCTUnwrap(target.isHittable ? target : nil, "Element is not hittable: \(target)")
    }
}
