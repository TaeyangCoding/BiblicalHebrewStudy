import XCTest

final class StudyFlowTests: XCTestCase {
    @MainActor
    func testCopyStudyAndPersistGradedAttempt() throws {
        let app = launchIsolatedApp()
        let verse = element("verse", in: app)
        XCTAssertTrue(verse.waitForExistence(timeout: 5))
        XCTAssertTrue(verse.label.contains("הַשָּׁמַיִם"))

        let copy = element("copy-home", in: app)
        try reveal(copy, in: app).tap()
        XCTAssertTrue(copy.label.contains("복사됨"))
        attachScreenshot(of: app, named: "홈 · 창세기 본문")

        try reveal(element("catalog-link", in: app), in: app).tap()
        try reveal(element("chapter-1", in: app), in: app).tap()
        try reveal(element("start-practice", in: app), in: app).tap()

        for selection in [1, 1, 2] {
            let submit = element("submit-answer", in: app)
            XCTAssertTrue(submit.exists)
            XCTAssertFalse(submit.isEnabled)

            try reveal(element("option-\(selection)", in: app), in: app).tap()
            try reveal(submit, in: app).tap()
        }

        let score = element("result-score", in: app)
        XCTAssertTrue(score.waitForExistence(timeout: 5))
        XCTAssertTrue(score.label.replacingOccurrences(of: " ", with: "").contains("2/3"))
        attachScreenshot(of: app, named: "1장 · 3문항 채점 결과")

        app.terminate()
        app.launch()
        try reveal(element("history-link", in: app), in: app).tap()
        try reveal(element("attempt-1", in: app), in: app).tap()
        XCTAssertTrue(score.waitForExistence(timeout: 5))
        XCTAssertTrue(score.label.replacingOccurrences(of: " ", with: "").contains("2/3"))

        app.terminate()
        let freshApp = launchIsolatedApp()
        try reveal(element("history-link", in: freshApp), in: freshApp).tap()
        XCTAssertTrue(freshApp.staticTexts["아직 공부한 주제가 없습니다"].waitForExistence(timeout: 5))
        XCTAssertFalse(element("attempt-1", in: freshApp).exists)
    }

    @MainActor
    func testAvailableAndUpcomingChaptersHaveDifferentDestinations() throws {
        let app = launchIsolatedApp()
        try reveal(element("catalog-link", in: app), in: app).tap()
        attachScreenshot(of: app, named: "문법 목록")

        try reveal(element("chapter-11", in: app), in: app).tap()
        _ = try reveal(element("start-practice", in: app), in: app)
        let back = app.navigationBars.buttons.firstMatch
        XCTAssertTrue(back.exists)
        back.tap()

        try reveal(element("chapter-12", in: app), in: app).tap()
        XCTAssertTrue(element("unavailable-title", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(element("start-practice", in: app).exists)
    }

    @MainActor
    func testEveryAvailableChapterCompletesAndPersists() throws {
        let chapters = [
            (1, [1, 0, 2]), (2, [1, 0, 2]), (3, [2, 0, 1]),
            (4, [0, 1, 2]), (5, [1, 2, 0]), (6, [0, 2, 1]),
            (7, [1, 2, 0]), (8, [2, 0, 1]), (9, [1, 2, 0]),
            (10, [2, 0, 1]), (11, [0, 2, 1])
        ]
        let app = launchIsolatedApp()
        try reveal(element("catalog-link", in: app), in: app).tap()

        for (chapter, answers) in chapters {
            try XCTContext.runActivity(named: "\(chapter)장 예문과 문제 풀이") { _ in
                try reveal(element("chapter-\(chapter)", in: app), in: app).tap()
                let example = try reveal(element("example-text", in: app), in: app)
                XCTAssertTrue(example.label.unicodeScalars.contains { (0x05D0...0x05EA).contains($0.value) })

                try reveal(element("start-practice", in: app), in: app).tap()
                for answer in answers {
                    try reveal(element("option-\(answer)", in: app), in: app).tap()
                    try reveal(element("submit-answer", in: app), in: app).tap()
                }

                let score = element("result-score", in: app)
                XCTAssertTrue(score.waitForExistence(timeout: 5))
                XCTAssertEqual(score.label.replacingOccurrences(of: " ", with: ""), "3/3")
                app.navigationBars.buttons.firstMatch.tap()
                app.navigationBars.buttons.firstMatch.tap()
            }
        }

        app.terminate()
        app.launch()
        try reveal(element("history-link", in: app), in: app).tap()
        for (chapter, _) in chapters.reversed() {
            let attempt = try reveal(element("attempt-\(chapter)", in: app), in: app)
            XCTAssertTrue(attempt.label.replacingOccurrences(of: " ", with: "").contains("3/3"))
        }
    }

    @MainActor
    private func launchIsolatedApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment["STUDY_TEST_DEFAULTS"] = "StudyFlowTests.\(UUID().uuidString)"
        app.launch()
        return app
    }

    @MainActor
    private func element(_ identifier: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    @MainActor
    private func reveal(_ element: XCUIElement, in app: XCUIApplication) throws -> XCUIElement {
        for _ in 0..<9 where !element.isHittable {
            app.swipeUp()
        }

        return try XCTUnwrap(element.isHittable ? element : nil, "Element is not hittable: \(element)")
    }

    @MainActor
    private func attachScreenshot(of app: XCUIApplication, named name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
