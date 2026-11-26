import XCTest

final class VocabularyFlowTests: XCTestCase {
    @MainActor
    func testChapterTwelveVocabularyCardsAndReading() throws {
        let app = XCUIApplication()
        app.launchEnvironment["STUDY_TEST_DEFAULTS"] = "VocabularyFlowTests.\(UUID().uuidString)"
        app.launch()
        app.tabBars.buttons["단어"].tap()
        try reveal("vocabulary-chapter-picker", in: app).tap()
        let chapter = app.buttons.matching(NSPredicate(
            format: "identifier == %@ OR label BEGINSWITH %@", "word-chapter-12", "12장 "
        )).firstMatch
        XCTAssertTrue(chapter.waitForExistence(timeout: 5))
        chapter.tap()
        XCTAssertTrue(element("vocabulary-scope", in: app).label.contains("12장 단어 · 5개"))
        try reveal("vocabulary-practice", in: app).tap()
        XCTAssertEqual(element("vocabulary-session-word", in: app).label, "בָּרָא")
        XCTAssertEqual(element("vocabulary-session-position", in: app).label, "5장 중 1번째 카드")
        try reveal("vocabulary-reveal", in: app).tap()
        XCTAssertTrue(element("vocabulary-session-meaning", in: app).label.contains("창조했다"))
        XCTAssertTrue(element("vocabulary-pronunciation-hangul", in: app).label.contains("바라"))
        XCTAssertTrue(element("vocabulary-pronunciation-reading", in: app).label.contains("bara"))
        try reveal("vocabulary-known", in: app).tap()
        XCTAssertEqual(element("vocabulary-session-word", in: app).label, "קָרָא")
    }

    @MainActor
    func testListPracticeReviewAndPersistence() throws {
        let app = XCUIApplication()
        app.launchEnvironment["STUDY_TEST_DEFAULTS"] = "VocabularyFlowTests.\(UUID().uuidString)"
        app.launch()

        app.tabBars.buttons["단어"].tap()
        XCTAssertTrue(element("vocabulary-practice", in: app).isHittable)
        XCTAssertTrue(element("vocabulary-review", in: app).isHittable)
        XCTAssertTrue(element("vocabulary-scope", in: app).label.contains("60개"))
        attachScreenshot(of: app, named: "단어 · 카드 시작과 복습")

        try reveal("vocabulary-filter-mine", in: app).tap()
        XCTAssertTrue(element("vocabulary-empty", in: app).waitForExistence(timeout: 5))
        try reveal("vocabulary-filter-basic", in: app).tap()
        XCTAssertTrue(app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH %@", "vocabulary-row-"))
            .firstMatch.waitForExistence(timeout: 5))

        try reveal("vocabulary-chapter-picker", in: app).tap()
        let secondChapter = app.buttons.matching(NSPredicate(
            format: "identifier == %@ OR label BEGINSWITH %@", "word-chapter-2", "2장 "
        )).firstMatch
        XCTAssertTrue(secondChapter.waitForExistence(timeout: 5))
        secondChapter.tap()
        XCTAssertTrue(element("vocabulary-row-or", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(element("vocabulary-row-eretz", in: app).exists)
        XCTAssertTrue(element("vocabulary-scope", in: app).label.contains("5개"))
        try reveal("vocabulary-chapter-picker", in: app).tap()
        app.buttons["모든 장"].tap()
        XCTAssertTrue(element("vocabulary-row-eretz", in: app).waitForExistence(timeout: 5))
        attachScreenshot(of: app, named: "기본 단어 목록")
        try reveal("vocabulary-review", in: app).tap()
        XCTAssertTrue(element("vocabulary-review-empty", in: app).waitForExistence(timeout: 5))
        try goBack(in: app)

        try reveal("vocabulary-practice", in: app).tap()
        XCTAssertFalse(element("vocabulary-pronunciation-reading", in: app).exists)
        XCTAssertFalse(element("vocabulary-pronunciation-hangul", in: app).exists)
        XCTAssertFalse(element("vocabulary-session-meaning", in: app).exists)
        attachScreenshot(of: app, named: "단어 카드 · 앞면")
        try reveal("vocabulary-reveal", in: app).tap()
        let reading = element("vocabulary-pronunciation-reading", in: app)
        XCTAssertTrue(reading.waitForExistence(timeout: 5))
        XCTAssertTrue(reading.label.contains("erets"))
        let hangul = element("vocabulary-pronunciation-hangul", in: app)
        XCTAssertTrue(hangul.waitForExistence(timeout: 5))
        XCTAssertTrue(hangul.label.contains("에레츠"))
        XCTAssertTrue(element("vocabulary-session-meaning", in: app).exists)
        attachScreenshot(of: app, named: "단어 카드 · 뜻과 읽기")
        let remembered = element("vocabulary-session-word", in: app).label
        try reveal("vocabulary-known", in: app).tap()
        let needsPractice = try grade(in: app, with: "vocabulary-again")
        XCTAssertNotEqual(remembered, needsPractice)
        try goBack(in: app)

        try reveal("vocabulary-filter-mine", in: app).tap()
        XCTAssertTrue(element("vocabulary-empty", in: app).waitForExistence(timeout: 5))
        try reveal("vocabulary-review", in: app).tap()
        XCTAssertFalse(element("vocabulary-review-empty", in: app).exists)
        try reveal("vocabulary-review-start", in: app).tap()
        let firstReview = try grade(in: app, with: "vocabulary-known")
        let secondReview = try grade(in: app, with: "vocabulary-again")
        XCTAssertEqual(firstReview, needsPractice)
        XCTAssertEqual(secondReview, remembered)
        XCTAssertTrue(element("vocabulary-session-complete", in: app).waitForExistence(timeout: 5))
        XCTAssertTrue(element("vocabulary-summary-studied", in: app).label.contains("2"))
        XCTAssertTrue(element("vocabulary-summary-remembered", in: app).label.contains("1"))
        XCTAssertTrue(element("vocabulary-summary-again", in: app).label.contains("1"))
        attachScreenshot(of: app, named: "복습 결과")
        try reveal("vocabulary-summary-done", in: app).tap()
        XCTAssertTrue(element("vocabulary-review-start", in: app).waitForExistence(timeout: 5))

        app.terminate()
        app.launch()
        app.tabBars.buttons["단어"].tap()
        try reveal("vocabulary-review", in: app).tap()
        try reveal("vocabulary-review-start", in: app).tap()
        let card = element("vocabulary-session-word", in: app)
        XCTAssertTrue(card.waitForExistence(timeout: 5))
        XCTAssertEqual(card.label, remembered)

        _ = try grade(in: app, with: "vocabulary-known")
        _ = try grade(in: app, with: "vocabulary-known")
        XCTAssertTrue(element("vocabulary-session-complete", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(element("vocabulary-summary-history", in: app).exists)
    }

    @MainActor
    private func grade(in app: XCUIApplication, with identifier: String) throws -> String {
        let card = element("vocabulary-session-word", in: app)
        XCTAssertTrue(card.waitForExistence(timeout: 5))
        let hebrew = card.label
        let gradeButton = element(identifier, in: app)
        let meaning = element("vocabulary-session-meaning", in: app)
        XCTAssertFalse(meaning.exists)
        XCTAssertFalse(gradeButton.exists && gradeButton.isEnabled)
        try reveal("vocabulary-reveal", in: app).tap()
        XCTAssertTrue(meaning.waitForExistence(timeout: 5))
        try reveal(identifier, in: app).tap()
        return hebrew
    }

    @MainActor
    private func goBack(in app: XCUIApplication) throws {
        let close = element("vocabulary-session-close", in: app)
        if close.isHittable {
            close.tap()
            return
        }
        let back = app.navigationBars.buttons.firstMatch
        _ = try XCTUnwrap(back.isHittable ? back : nil, "No visible back button")
        back.tap()
    }

    @MainActor
    private func element(_ identifier: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    @MainActor
    private func attachScreenshot(of app: XCUIApplication, named name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor
    private func reveal(_ identifier: String, in app: XCUIApplication) throws -> XCUIElement {
        let target = element(identifier, in: app)
        for _ in 0..<3 where !target.isHittable && target.exists {
            app.swipeDown()
        }
        for _ in 0..<5 where !target.isHittable {
            app.swipeUp()
        }
        return try XCTUnwrap(target.isHittable ? target : nil, "Element is not hittable: \(identifier)")
    }
}
