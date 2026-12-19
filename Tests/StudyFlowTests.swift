import XCTest

final class StudyFlowTests: XCTestCase {
    @MainActor
    func testHomeRoutingAndImmediateGrammarFeedback() throws {
        let app = launchIsolatedApp()
        let next = element("home-next-lesson", in: app)
        let start = element("home-start-lesson", in: app)
        XCTAssertTrue(next.waitForExistence(timeout: 5))
        XCTAssertTrue(next.label.contains("히브리어 알파벳"))
        XCTAssertEqual(start.label, "학습 시작")
        XCTAssertTrue(app.staticTexts["12장 중 0장 완료"].exists)
        attachScreenshot(of: app, named: "새 홈 화면")

        try reveal(start, in: app).tap()
        XCTAssertTrue(element("alphabet-quiz-name", in: app).waitForExistence(timeout: 5))
        try reveal(element("start-practice", in: app), in: app).tap()
        let submit = element("submit-answer", in: app)
        let feedback = element("practice-feedback", in: app)
        for (index, selection) in [1, 3, 0, 2, 0].enumerated() {
            let progress = app.staticTexts["문제 \(index + 1) / 5"]
            XCTAssertTrue(progress.exists)
            XCTAssertFalse(feedback.exists)
            XCTAssertEqual(submit.label, "정답 확인")
            if index == 0 {
                try reveal(element("option-0", in: app), in: app).tap()
            }
            let option = try reveal(element("option-\(selection)", in: app), in: app)
            option.tap()
            let frame = submit.frame
            submit.tap()
            XCTAssertTrue(progress.exists)
            XCTAssertTrue(feedback.exists)
            XCTAssertTrue(feedback.label.hasPrefix(index == 4 ? "오답" : "정답"))
            XCTAssertFalse(option.isEnabled)
            XCTAssertEqual(submit.frame, frame)
            XCTAssertFalse(submit.isEnabled)
            let nextQuestion = element("continue-answer", in: app)
            XCTAssertEqual(nextQuestion.label, index == 4 ? "결과 보기" : "다음 문제")
            if index == 0 { attachScreenshot(of: app, named: "문법 문제 · 정답과 해설") }
            nextQuestion.tap()
        }
        let score = element("result-score", in: app)
        XCTAssertTrue(score.waitForExistence(timeout: 5))
        XCTAssertEqual(score.label.replacingOccurrences(of: " ", with: ""), "4/5")
        app.terminate()
        app.launch()

        XCTAssertTrue(next.waitForExistence(timeout: 5))
        XCTAssertTrue(next.label.contains("모음 부호 읽기"))
        XCTAssertTrue(app.staticTexts["12장 중 1장 완료"].exists)
        XCTAssertEqual(start.label, "이어서 학습")
        try reveal(start, in: app).tap()
        XCTAssertTrue(element("vowel-recall", in: app).waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()

        app.tabBars.buttons["문법"].tap()
        XCTAssertEqual(element("chapter-1", in: app).value as? String, "진도율 100%")
        app.tabBars.buttons["단어"].tap()
        XCTAssertTrue(element("vocabulary-filter-basic", in: app).exists)
        app.tabBars.buttons["홈"].tap()
        XCTAssertFalse(app.tabBars.buttons["학습 기록"].exists)

        let verse = try reveal(element("verse", in: app), in: app)
        XCTAssertTrue(verse.label.contains("הַשָּׁמַיִם"))
        verse.doubleTap()
        XCTAssertTrue(element("home-verse-copied", in: app).exists)
        try reveal(element("study-support", in: app), in: app).tap()
        XCTAssertTrue(app.navigationBars["출처 및 개인정보"].exists)
    }

    @MainActor
    func testAlphabetLayoutPreview() throws {
        let app = launchIsolatedApp()
        app.tabBars.buttons["문법"].tap()
        try reveal(element("chapter-1", in: app), in: app).tap()
        let grammar = try reveal(element("chapter-grammar", in: app), in: app)
        let letters = try reveal(element("alphabet-learning-link", in: app), in: app)
        let finalForms = try reveal(element("start-practice", in: app), in: app)
        XCTAssertLessThan(grammar.frame.minY, letters.frame.minY)
        XCTAssertLessThan(letters.frame.minY, finalForms.frame.minY)
        XCTAssertFalse(element("alphabet-group-picker", in: app).exists)
        _ = try reveal(element("alphabet-quiz-name", in: app), in: app)
        attachScreenshot(of: app, named: "알파벳 연습 첫 화면")
        try reveal(element("chapter-grammar", in: app), in: app).tap()
        attachScreenshot(of: app, named: "알파벳 문법 설명")
    }

    @MainActor
    func testAlphabetChapterOmitsSentenceExamplesAndCopy() throws {
        let app = launchIsolatedApp()
        app.tabBars.buttons["문법"].tap()
        try reveal(element("chapter-1", in: app), in: app).tap()
        _ = try reveal(element("study-chapter-sources", in: app), in: app)
        XCTAssertFalse(element("example-text", in: app).exists)
        XCTAssertFalse(element("copy-example", in: app).exists)
        app.navigationBars.buttons.firstMatch.tap()
        try reveal(element("chapter-2", in: app), in: app).tap()
        try reveal(element("chapter-grammar", in: app), in: app).tap()
        _ = try reveal(element("example-text", in: app), in: app)
        XCTAssertFalse(element("copy-example", in: app).exists)
    }

    @MainActor
    func testAlphabetLearningListAndBack() throws {
        let app = launchIsolatedApp()
        try reveal(element("home-start-lesson", in: app), in: app).tap()
        try reveal(element("alphabet-learning-link", in: app), in: app).tap()
        XCTAssertTrue(app.navigationBars["알파벳 학습"].waitForExistence(timeout: 5))
        XCTAssertTrue(element("alphabet-learning-letter-1", in: app).label.contains("알레프"))
        let finalForm = element("alphabet-learning-letter-11", in: app)
        XCTAssertTrue(finalForm.label.contains("문미형"))
        let dottedForms = element("alphabet-learning-letter-21", in: app)
        for text in ["신", "שׂ", "쉰", "שׁ"] {
            XCTAssertTrue(dottedForms.label.contains(text), text)
        }
        let last = element("alphabet-learning-letter-22", in: app)
        XCTAssertTrue(last.label.contains("타브"))
        XCTAssertFalse(element("alphabet-group-picker", in: app).exists)
        XCTAssertFalse(element("copy-example", in: app).exists)
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.navigationBars["1장"].waitForExistence(timeout: 5))
        attachScreenshot(of: app, named: "알파벳 학습 진입 카드")
        try reveal(element("alphabet-learning-link", in: app), in: app).tap()
        XCTAssertTrue(element("alphabet-learning-letter-1", in: app).waitForExistence(timeout: 5))
        attachScreenshot(of: app, named: "알파벳 학습 목록")
        app.navigationBars.buttons.firstMatch.tap()
        try reveal(element("alphabet-quiz-name", in: app), in: app).tap()
        XCTAssertTrue(app.staticTexts["문제 1 / 23"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testAlphabetRedesignedEntryPoints() throws {
        let app = launchIsolatedApp(noHebrewVoice: true)
        app.tabBars.buttons["문법"].tap()
        try reveal(element("chapter-1", in: app), in: app).tap()
        let explanation = app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "히브리어의 기본 알파벳은 22개입니다")).firstMatch
        XCTAssertFalse(explanation.exists)
        try reveal(element("chapter-grammar", in: app), in: app).tap()
        XCTAssertTrue(explanation.waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()
        try reveal(element("start-practice", in: app), in: app).tap()
        XCTAssertTrue(element("option-0", in: app).waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()

        XCTAssertFalse(element("alphabet-quiz-listen", in: app).exists)
        let destinations = [
            ("alphabet-quiz-name", "option-0"),
            ("alphabet-quiz-shape", "option-0"),
            ("alphabet-writing", "alphabet-writing-pad"),
            ("alphabet-recall", "alphabet-recall-glyph")
        ]
        for (link, destination) in destinations {
            try reveal(element(link, in: app), in: app).tap()
            XCTAssertTrue(element(destination, in: app).waitForExistence(timeout: 5), link)
            if link == "alphabet-quiz-name" {
                XCTAssertTrue(app.staticTexts["문제 1 / 23"].exists)
            }
            app.navigationBars.buttons.firstMatch.tap()
        }


    }

    @MainActor
    func testAlphabetWritingPadAndToggle() throws {
        let app = launchIsolatedApp()
        app.tabBars.buttons["문법"].tap()
        try reveal(element("chapter-1", in: app), in: app).tap()
        try reveal(element("alphabet-writing", in: app), in: app).tap()
        let glyph = element("alphabet-writing-example", in: app)
        let toggle = try reveal(element("alphabet-writing-toggle-example", in: app), in: app)
        XCTAssertEqual(toggle.label, "알파벳 숨기기")
        XCTAssertGreaterThan(toggle.frame.minY, glyph.frame.minY)
        let pad = try reveal(element("alphabet-writing-pad", in: app), in: app)
        XCTAssertGreaterThan(pad.frame.height, 280)
        XCTAssertGreaterThan(pad.frame.minY, toggle.frame.minY)
        attachScreenshot(of: app, named: "넓어진 알파벳 쓰기 패드")
        pad.coordinate(withNormalizedOffset: CGVector(dx: 0.30, dy: 0.30))
            .press(forDuration: 0.05, thenDragTo: pad.coordinate(withNormalizedOffset: CGVector(dx: 0.65, dy: 0.62)))
        let clear = element("alphabet-writing-clear", in: app)
        XCTAssertTrue(clear.isEnabled)
        toggle.tap()
        XCTAssertFalse(glyph.exists)
        XCTAssertEqual(toggle.label, "알파벳 보기")
        XCTAssertTrue(clear.isEnabled)
        try reveal(element("alphabet-writing-next", in: app), in: app).tap()
        XCTAssertTrue(app.staticTexts["글자 2 / 23"].exists)
    }

    @MainActor
    func testAlphabetHiddenWritingExamplePersistsAcrossNextLetter() throws {
        let app = launchIsolatedApp()
        app.tabBars.buttons["문법"].tap()
        try reveal(element("chapter-1", in: app), in: app).tap()
        try reveal(element("alphabet-writing", in: app), in: app).tap()
        XCTAssertTrue(app.staticTexts["글자 1 / 23"].exists)
        let toggle = element("alphabet-writing-toggle-example", in: app)
        let example = element("alphabet-writing-example", in: app)
        XCTAssertEqual(example.label, "א")
        try reveal(toggle, in: app).tap()
        XCTAssertFalse(example.exists)
        try reveal(element("alphabet-writing-next", in: app), in: app).tap()
        XCTAssertFalse(example.exists)
        try reveal(toggle, in: app).tap()
        XCTAssertEqual(example.label, "ב")
        app.navigationBars.buttons.firstMatch.tap()
        try reveal(element("alphabet-quiz-name", in: app), in: app).tap()
        XCTAssertTrue(app.staticTexts["문제 1 / 23"].exists)
    }

    @MainActor
    func testGrammarDetailNavigationAcrossChapters() throws {
        let app = launchIsolatedApp()
        app.tabBars.buttons["문법"].tap()
        let examples = [
            (1, "히브리어 알파벳", "오른쪽부터 읽기"),
            (2, "모음 부호 읽기", "모음표 요약"),
            (5, "정관사와 연결하는 바브", "핵심 정리"),
            (12, "동사의 어근과 어간", "핵심 정리"),
        ]

        for (id, title, section) in examples {
            try reveal(element("chapter-\(id)", in: app), in: app).tap()
            XCTAssertFalse(app.staticTexts[section].exists)
            try reveal(element("chapter-grammar", in: app), in: app).tap()
            XCTAssertTrue(app.navigationBars["문법 설명"].waitForExistence(timeout: 5))
            XCTAssertEqual(element("grammar-detail-title", in: app).label, title)
            XCTAssertTrue(app.staticTexts[section].exists)
            XCTAssertFalse(element("copy-example", in: app).exists)
            if id == 5 { attachScreenshot(of: app, named: "5장 문법 설명") }
            app.navigationBars.buttons.firstMatch.tap()
            XCTAssertTrue(element("chapter-grammar", in: app).exists)
            app.navigationBars.buttons.firstMatch.tap()
        }

        try reveal(element("chapter-13", in: app), in: app).tap()
        XCTAssertTrue(element("unavailable-title", in: app).exists)
        XCTAssertFalse(element("chapter-grammar", in: app).exists)
    }

    @MainActor
    func testVowelGrammarScreenShowsReferenceTables() throws {
        let app = launchIsolatedApp()
        app.tabBars.buttons["문법"].tap()
        try reveal(element("chapter-2", in: app), in: app).tap()
        let grammar = try reveal(element("chapter-grammar", in: app), in: app)
        XCTAssertTrue(grammar.label.contains("문법 설명"))
        XCTAssertFalse(element("chapter-grammar-disclosure", in: app).exists)
        XCTAssertFalse(app.buttons["모음 학습"].exists)
        XCTAssertLessThan(grammar.frame.minY, element("vowel-recall", in: app).frame.minY)
        grammar.tap()
        XCTAssertTrue(app.navigationBars["문법 설명"].waitForExistence(timeout: 5))
        let longQamats = try reveal(element("vowel-learning-row-카메츠", in: app), in: app)
        XCTAssertTrue(longQamats.label.contains("아"))
        attachScreenshot(of: app, named: "2장 문법 설명 · 모음표")
        let shortQamats = try reveal(element("vowel-learning-row-카메츠-하투프", in: app), in: app)
        XCTAssertTrue(shortQamats.label.contains("오"))
        _ = try reveal(element("vowel-learning-row-하테프-카메츠", in: app), in: app)
        _ = try reveal(element("vowel-learning-row-체레-요드", in: app), in: app)
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.navigationBars["2장"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testVowelRecallAndWritingLayout() throws {
        let app = launchIsolatedApp()
        app.tabBars.buttons["문법"].tap()
        try reveal(element("chapter-2", in: app), in: app).tap()
        try reveal(element("vowel-recall", in: app), in: app).tap()
        let glyph = element("vowel-recall-example", in: app)
        let answer = element("vowel-recall-answer", in: app)
        let action = try reveal(element("vowel-recall-action", in: app), in: app)
        let actionFrame = action.frame
        XCTAssertEqual(glyph.label, "אַ")
        XCTAssertEqual(action.label, "정답 보기")
        XCTAssertFalse(answer.exists)
        action.tap()
        XCTAssertEqual(answer.label, "파타흐")
        XCTAssertGreaterThanOrEqual(answer.frame.minY, glyph.frame.maxY)
        XCTAssertEqual(action.frame, actionFrame)
        XCTAssertEqual(action.label, "다음")
        XCTAssertFalse(app.buttons["헷갈렸어요"].exists)
        XCTAssertFalse(app.buttons["기억했어요"].exists)
        app.buttons["무작위"].tap()
        XCTAssertEqual(glyph.label, "אַ")
        XCTAssertEqual(answer.label, "파타흐")
        app.buttons["순서대로"].tap()
        action.tap()
        XCTAssertEqual(glyph.label, "יָד")
        XCTAssertTrue(app.staticTexts["‘손’을 뜻하는 이 단어의 첫 모음을 보세요."].exists)
        XCTAssertFalse(answer.exists)
        XCTAssertEqual(action.label, "정답 보기")
        app.navigationBars.buttons.firstMatch.tap()

        try reveal(element("vowel-writing", in: app), in: app).tap()
        let example = element("vowel-writing-example", in: app)
        let pad = try reveal(element("vowel-writing-pad", in: app), in: app)
        let toggle = element("vowel-writing-toggle-example", in: app)
        XCTAssertGreaterThan(pad.frame.height, 280)
        XCTAssertGreaterThanOrEqual(toggle.frame.minY, example.frame.maxY)
        XCTAssertEqual(toggle.label, "모음 예시 숨기기")
        pad.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.25))
            .press(forDuration: 0.05, thenDragTo: pad.coordinate(withNormalizedOffset: CGVector(dx: 0.65, dy: 0.55)))
        let clear = element("vowel-writing-clear", in: app)
        XCTAssertTrue(clear.isEnabled)
        let random = app.buttons["무작위"]
        for _ in 0..<4 where !random.isHittable {
            // Scroll in the gutter so this gesture does not add a stroke on the pad.
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: 0.35))
                .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: 0.75)))
        }
        random.tap()
        XCTAssertEqual(example.label, "אַ")
        XCTAssertTrue(clear.isEnabled)
        toggle.tap()
        XCTAssertFalse(example.exists)
        XCTAssertEqual(toggle.label, "모음 예시 보기")
        XCTAssertTrue(clear.isEnabled)
    }

    @MainActor
    func testChapterLearningRoutesAndUpcomingStatus() throws {
        let app = launchIsolatedApp()
        app.tabBars.buttons["문법"].tap()
        try reveal(element("chapter-3", in: app), in: app).tap()
        XCTAssertFalse(element("example-text", in: app).exists)
        try reveal(element("chapter-learning", in: app), in: app).tap()
        XCTAssertTrue(app.navigationBars["3장 학습"].waitForExistence(timeout: 5))
        XCTAssertTrue(element("example-text", in: app).exists)
        let copy = try reveal(element("copy-example", in: app), in: app)
        copy.tap()
        XCTAssertTrue(copy.label.contains("복사됨"))
        app.navigationBars.buttons.firstMatch.tap()
        try reveal(element("start-practice", in: app), in: app).tap()
        XCTAssertTrue(element("option-0", in: app).waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()
        app.navigationBars.buttons.firstMatch.tap()

        try reveal(element("chapter-12", in: app), in: app).tap()
        try reveal(element("chapter-learning", in: app), in: app).tap()
        XCTAssertTrue(app.navigationBars["12장 학습"].waitForExistence(timeout: 5))
        XCTAssertTrue(element("example-text", in: app).exists)
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(element("start-practice", in: app).exists)
        app.navigationBars.buttons.firstMatch.tap()

        try reveal(element("chapter-13", in: app), in: app).tap()
        XCTAssertTrue(element("unavailable-title", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(element("chapter-learning", in: app).exists)
        XCTAssertFalse(element("start-practice", in: app).exists)
    }

    @MainActor
    func testVowelCardsQuizModesAndWritingFromGrammarTab() throws {
        let app = launchIsolatedApp()
        app.tabBars.buttons["문법"].tap()
        try reveal(element("chapter-2", in: app), in: app).tap()
        try reveal(element("vowel-recall", in: app), in: app).tap()

        let action = element("vowel-recall-action", in: app)
        for _ in 0..<14 {
            XCTAssertTrue(element("vowel-recall-example", in: app).exists)
            XCTAssertFalse(element("vowel-recall-answer", in: app).exists)
            try reveal(action, in: app).tap()
            XCTAssertTrue(element("vowel-recall-answer", in: app).exists)
            try reveal(action, in: app).tap()
        }
        XCTAssertTrue(element("vowel-recall-complete", in: app).exists)
        app.navigationBars.buttons.firstMatch.tap()

        for (mode, optionCount) in [("name", 4), ("category", 3)] {
            try reveal(element("vowel-quiz-\(mode)", in: app), in: app).tap()
            let labels = (0..<optionCount).map { element("option-\($0)", in: app).label }
            XCTAssertEqual(Set(labels).count, optionCount)
            XCTAssertFalse(element("option-\(optionCount)", in: app).exists)
            try reveal(element("option-0", in: app), in: app).tap()
            try reveal(element("submit-answer", in: app), in: app).tap()
            XCTAssertTrue(element("vowel-feedback", in: app).exists)
            app.navigationBars.buttons.firstMatch.tap()
        }

        try reveal(element("vowel-writing", in: app), in: app).tap()
        XCTAssertEqual(element("vowel-writing-example", in: app).label, "אַ")
        try reveal(element("vowel-writing-toggle-example", in: app), in: app).tap()
        XCTAssertFalse(element("vowel-writing-example", in: app).exists)
    }

    @MainActor
    func testWordPronunciationQuizCompletesAndRestoresAttempt() throws {
        let app = launchIsolatedApp()
        app.tabBars.buttons["문법"].tap()
        try reveal(element("chapter-2", in: app), in: app).tap()
        let start = try reveal(element("start-practice", in: app), in: app)
        XCTAssertTrue(start.label.contains("단어 발음 고르기 · 20문제"))
        XCTAssertFalse(element("vowel-quiz-sound", in: app).exists)
        start.tap()

        let word = element("practice-hebrew", in: app)
        let feedback = element("vowel-feedback", in: app)
        let submit = element("submit-answer", in: app)
        var seen: Set<String> = []
        var correctCount = 0
        for index in 0..<20 {
            XCTAssertTrue(app.staticTexts["문제 \(index + 1) / 20"].exists)
            let spelling = word.label
            XCTAssertTrue(seen.insert(spelling).inserted)
            let options = (0..<4).map { element("option-\($0)", in: app) }
            let choices = options.map(\.label)
            XCTAssertEqual(Set(choices).count, 4)

            let selection = spelling == "סוּר"
                ? try XCTUnwrap(choices.firstIndex { $0.contains("사르") }) : 0
            options[selection].tap()
            submit.tap()
            XCTAssertTrue(feedback.exists)
            XCTAssertTrue(feedback.label.contains("뜻"))
            if spelling == "סוּר" {
                XCTAssertTrue(feedback.label.contains("수르"))
                XCTAssertTrue(feedback.label.contains("물러서라"))
            }
            if feedback.label.hasPrefix("정답") { correctCount += 1 }
            element("continue-answer", in: app).tap()
        }

        let score = element("result-score", in: app)
        XCTAssertTrue(score.waitForExistence(timeout: 5))
        let expected = "\(correctCount)/20"
        XCTAssertEqual(score.label.replacingOccurrences(of: " ", with: ""), expected)
        XCTAssertFalse(element("history-link", in: app).exists)
        try reveal(element("review-missed", in: app), in: app).tap()
        XCTAssertTrue(app.staticTexts["문제 1 / \(20 - correctCount)"].exists)
        app.terminate()
        app.launch()
        app.tabBars.buttons["문법"].tap()
        XCTAssertEqual(element("chapter-2", in: app).value as? String, "진도율 100%")
    }

    @MainActor
    func testAlphabetRecallRevealsNameBelowGlyphAndResetsOnNext() throws {
        let app = launchIsolatedApp()
        try reveal(element("home-start-lesson", in: app), in: app).tap()
        try reveal(element("alphabet-recall", in: app), in: app).tap()

        let glyph = element("alphabet-recall-glyph", in: app)
        let answer = element("alphabet-recall-answer", in: app)
        let action = try reveal(element("alphabet-recall-action", in: app), in: app)
        XCTAssertEqual(glyph.label, "א")
        XCTAssertFalse(answer.exists)
        XCTAssertEqual(action.label, "정답 보기")
        let initialFrame = action.frame
        XCTAssertGreaterThanOrEqual(initialFrame.height, 44)
        XCTAssertGreaterThan(initialFrame.width, app.frame.width * 0.8)
        action.tap()
        XCTAssertEqual(answer.label, "알레프")
        XCTAssertGreaterThanOrEqual(answer.frame.minY, glyph.frame.maxY)
        XCTAssertEqual(answer.frame.midX, glyph.frame.midX, accuracy: 5)
        XCTAssertFalse(element("alphabet-recall-play", in: app).exists)
        XCTAssertFalse(element("alphabet-recall-no-voice", in: app).exists)
        XCTAssertFalse(app.buttons["글자 이름 듣기"].exists)
        XCTAssertFalse(app.buttons["헷갈렸어요"].exists)
        XCTAssertFalse(app.buttons["정답 보기"].exists)
        XCTAssertEqual(app.buttons.matching(identifier: "alphabet-recall-action").count, 1)
        XCTAssertEqual(action.label, "다음")
        XCTAssertEqual(action.frame, initialFrame)
        action.tap()
        XCTAssertEqual(glyph.label, "ב")
        XCTAssertFalse(answer.exists)
        XCTAssertEqual(action.label, "정답 보기")
        XCTAssertEqual(action.frame, initialFrame)
    }

    @MainActor
    func testAlphabetPracticeOrderPreservesCurrentWork() throws {
        let app = launchIsolatedApp()
        try reveal(element("home-start-lesson", in: app), in: app).tap()
        try reveal(element("alphabet-recall", in: app), in: app).tap()

        let glyph = element("alphabet-recall-glyph", in: app)
        let answer = element("alphabet-recall-answer", in: app)
        let action = try reveal(element("alphabet-recall-action", in: app), in: app)
        XCTAssertTrue(app.buttons["순서대로"].isSelected)
        action.tap()
        try reveal(app.buttons["무작위"], in: app).tap()
        XCTAssertEqual(glyph.label, "א")
        XCTAssertEqual(answer.label, "알레프")
        XCTAssertEqual(action.label, "다음")
        try reveal(app.buttons["순서대로"], in: app).tap()
        action.tap()
        XCTAssertEqual(glyph.label, "ב")
        XCTAssertFalse(answer.exists)
        app.navigationBars.buttons.firstMatch.tap()

        try reveal(element("alphabet-writing", in: app), in: app).tap()
        let example = element("alphabet-writing-example", in: app)
        let clear = element("alphabet-writing-clear", in: app)
        let pad = try reveal(element("alphabet-writing-pad", in: app), in: app)
        XCTAssertTrue(app.buttons["순서대로"].isSelected)
        pad.coordinate(withNormalizedOffset: CGVector(dx: 0.30, dy: 0.30))
            .press(forDuration: 0.05, thenDragTo: pad.coordinate(withNormalizedOffset: CGVector(dx: 0.65, dy: 0.62)))
        XCTAssertTrue(clear.isEnabled)
        app.buttons["무작위"].tap()
        XCTAssertEqual(example.label, "א")
        XCTAssertTrue(clear.isEnabled)
        app.buttons["순서대로"].tap()
        XCTAssertTrue(clear.isEnabled)
        try reveal(element("alphabet-writing-next", in: app), in: app).tap()
        XCTAssertEqual(example.label, "ב")
        XCTAssertFalse(clear.isEnabled)
    }

    @MainActor
    func testAlphabetRecallCompletesAfterAllLetters() throws {
        let app = launchIsolatedApp(noHebrewVoice: true)
        app.tabBars.buttons["문법"].tap()
        try reveal(element("chapter-1", in: app), in: app).tap()
        try reveal(element("alphabet-recall", in: app), in: app).tap()

        let action = element("alphabet-recall-action", in: app)
        for _ in 0..<23 {
            XCTAssertTrue(element("alphabet-recall-glyph", in: app).exists)
            XCTAssertFalse(element("alphabet-recall-answer", in: app).exists)
            try reveal(action, in: app).tap()
            XCTAssertEqual(action.label, "다음")
            action.tap()
        }
        XCTAssertTrue(element("alphabet-recall-complete", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(action.exists)
    }

    @MainActor
    func testAlphabetQuizModesAndWritingFromGrammarTab() throws {
        let app = launchIsolatedApp()
        app.tabBars.buttons["문법"].tap()
        try reveal(element("chapter-1", in: app), in: app).tap()

        for mode in ["name", "shape"] {
            try reveal(element("alphabet-quiz-\(mode)", in: app), in: app).tap()
            for _ in 0..<23 {
                for index in 0..<4 {
                    XCTAssertTrue(element("option-\(index)", in: app).exists)
                }
                let submit = element("submit-answer", in: app)
                XCTAssertFalse(submit.isEnabled)
                try reveal(element("option-0", in: app), in: app).tap()
                submit.tap()
                XCTAssertTrue(element("alphabet-feedback", in: app).waitForExistence(timeout: 5))
                element("continue-answer", in: app).tap()
            }
            let score = element("result-score", in: app)
            XCTAssertTrue(score.waitForExistence(timeout: 5))
            XCTAssertTrue(score.label.replacingOccurrences(of: " ", with: "").hasSuffix("/23"))
            app.navigationBars.buttons.firstMatch.tap()
        }

        try reveal(element("alphabet-writing", in: app), in: app).tap()
        let canvas = try reveal(element("alphabet-writing-pad", in: app), in: app)
        let clear = element("alphabet-writing-clear", in: app)
        XCTAssertFalse(clear.isEnabled)
        canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.35, dy: 0.30))
            .press(forDuration: 0.05, thenDragTo: canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.65, dy: 0.68)))
        XCTAssertTrue(clear.isEnabled)
        try reveal(clear, in: app).tap()
        XCTAssertFalse(clear.isEnabled)
        for _ in 0..<23 {
            try reveal(element("alphabet-writing-next", in: app), in: app).tap()
        }
        XCTAssertTrue(element("alphabet-writing-complete", in: app).waitForExistence(timeout: 5))
    }

    @MainActor
    func testCopyStudyAndPersistGradedAttempt() throws {
        let app = launchIsolatedApp()
        let verse = element("verse", in: app)
        XCTAssertTrue(verse.waitForExistence(timeout: 5))
        XCTAssertTrue(verse.label.contains("הַשָּׁמַיִם"))

        try reveal(verse, in: app).doubleTap()
        XCTAssertTrue(element("home-verse-copied", in: app).exists)
        attachScreenshot(of: app, named: "홈 · 창세기 본문")

        app.tabBars.buttons["문법"].tap()
        try reveal(element("chapter-1", in: app), in: app).tap()
        try reveal(element("start-practice", in: app), in: app).tap()

        let basicForms = ["כ", "מ", "נ", "פ", "צ"]
        for (index, selection) in [1, 3, 0, 2, 0].enumerated() {
            XCTAssertEqual(element("practice-hebrew", in: app).label, basicForms[index])
            let choices = (0..<4).map { element("option-\($0)", in: app).label }
            XCTAssertEqual(Set(choices).count, 4)
            let submit = element("submit-answer", in: app)
            XCTAssertTrue(submit.exists)
            XCTAssertFalse(submit.isEnabled)

            try reveal(element("option-\(selection)", in: app), in: app).tap()
            try reveal(submit, in: app).tap()
            element("continue-answer", in: app).tap()
        }

        let score = element("result-score", in: app)
        XCTAssertTrue(score.waitForExistence(timeout: 5))
        XCTAssertTrue(score.label.replacingOccurrences(of: " ", with: "").contains("4/5"))
        attachScreenshot(of: app, named: "1장 · 5문항 채점 결과")

        app.terminate()
        app.launch()
        app.tabBars.buttons["문법"].tap()
        XCTAssertEqual(element("chapter-1", in: app).value as? String, "진도율 100%")

        app.terminate()
        let freshApp = launchIsolatedApp()
        freshApp.tabBars.buttons["문법"].tap()
        XCTAssertEqual(element("chapter-1", in: freshApp).value as? String, "진도율 0%")
    }

    @MainActor
    func testAvailableAndUpcomingChaptersHaveDifferentDestinations() throws {
        let app = launchIsolatedApp()
        app.tabBars.buttons["문법"].tap()
        attachScreenshot(of: app, named: "문법 목록")

        try reveal(element("chapter-11", in: app), in: app).tap()
        _ = try reveal(element("start-practice", in: app), in: app)
        let back = app.navigationBars.buttons.firstMatch
        XCTAssertTrue(back.exists)
        back.tap()

        try reveal(element("chapter-12", in: app), in: app).tap()
        _ = try reveal(element("start-practice", in: app), in: app)
        app.navigationBars.buttons.firstMatch.tap()

        try reveal(element("chapter-13", in: app), in: app).tap()
        XCTAssertTrue(element("unavailable-title", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(element("start-practice", in: app).exists)
        try reveal(element("unavailable-back-to-catalog", in: app), in: app).tap()
        XCTAssertTrue(app.navigationBars["문법 주제"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testPrimaryTabsAndSourceNotices() throws {
        let app = launchIsolatedApp()
        let tabs = app.tabBars.firstMatch
        XCTAssertTrue(tabs.waitForExistence(timeout: 5))
        for name in ["홈", "문법", "단어"] {
            XCTAssertTrue(tabs.buttons[name].exists, "Missing tab: \(name)")
        }

        XCTAssertFalse(tabs.buttons["학습 기록"].exists)
        tabs.buttons["문법"].tap()
        XCTAssertTrue(app.navigationBars["문법 주제"].waitForExistence(timeout: 5))

        tabs.buttons["단어"].tap()
        XCTAssertTrue(element("vocabulary-filter-basic", in: app).waitForExistence(timeout: 5))
        attachScreenshot(of: app, named: "단어 탭")

        tabs.buttons["홈"].tap()
        try reveal(element("study-support", in: app), in: app).tap()
        XCTAssertTrue(app.navigationBars["출처 및 개인정보"].waitForExistence(timeout: 5))
        try reveal(app.buttons["Ezra SIL 라이선스"].firstMatch, in: app).tap()
        XCTAssertTrue(app.navigationBars["Ezra SIL 라이선스"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testFixedGrammarQuizzesCompleteAndPersist() throws {
        let chapters = [
            (1, [1, 3, 0, 2, 1]), (3, [2, 0, 1]),
            (5, [1, 2, 0]), (6, [0, 2, 1]),
            (7, [1, 2, 0]), (8, [2, 0, 1]), (9, [1, 2, 0]),
            (10, [2, 0, 1]), (11, [0, 2, 1]), (12, [1, 2, 0])
        ]
        let app = launchIsolatedApp()
        app.tabBars.buttons["문법"].tap()

        for (chapter, answers) in chapters {
            try XCTContext.runActivity(named: "\(chapter)장 예문과 문제 풀이") { _ in
                try reveal(element("chapter-\(chapter)", in: app), in: app).tap()
                if chapter == 5 {
                    XCTAssertTrue(element("chapter-grammar", in: app).waitForExistence(timeout: 5))
                    attachScreenshot(of: app, named: "문법 설명 · 혼합 글꼴")
                }
                if chapter != 1 {
                    try reveal(element("chapter-learning", in: app), in: app).tap()
                    let example = try reveal(element("example-text", in: app), in: app)
                    XCTAssertTrue(example.label.unicodeScalars.contains { (0x05D0...0x05EA).contains($0.value) })
                    app.navigationBars.buttons.firstMatch.tap()
                }

                try reveal(element("start-practice", in: app), in: app).tap()
                for answer in answers {
                    try reveal(element("option-\(answer)", in: app), in: app).tap()
                    let submit = try reveal(element("submit-answer", in: app), in: app)
                    submit.tap()
                    element("continue-answer", in: app).tap()
                }

                let score = element("result-score", in: app)
                XCTAssertTrue(score.waitForExistence(timeout: 5))
                XCTAssertEqual(score.label.replacingOccurrences(of: " ", with: ""), "\(answers.count)/\(answers.count)")
                app.navigationBars.buttons.firstMatch.tap()
                app.navigationBars.buttons.firstMatch.tap()
            }
        }

        app.terminate()
        app.launch()
        app.tabBars.buttons["문법"].tap()
        for (chapter, _) in chapters {
            let chapterRow = try reveal(element("chapter-\(chapter)", in: app), in: app)
            XCTAssertEqual(chapterRow.value as? String, "진도율 100%")
        }
        app.tabBars.buttons["홈"].tap()
        let next = element("home-next-lesson", in: app)
        XCTAssertTrue(next.waitForExistence(timeout: 5))
        XCTAssertTrue(next.label.contains("모음 부호 읽기"))
    }

    @MainActor
    func testNounPracticeModesAndReview() throws {
        let app = launchIsolatedApp()
        app.tabBars.buttons["문법"].tap()
        try reveal(element("chapter-4", in: app), in: app).tap()
        XCTAssertFalse(element("start-practice", in: app).exists)
        try reveal(element("chapter-grammar", in: app), in: app).tap()
        XCTAssertTrue(app.staticTexts["기본 어미 비교"].exists)
        XCTAssertTrue(app.staticTexts["∅ · 어미 없음"].exists)
        attachScreenshot(of: app, named: "4장 · 기본 어미 비교")
        app.navigationBars.buttons.firstMatch.tap()

        for (mode, title) in [("singular", "단수 찾기"), ("plural", "단수에서 복수 고르기")] {
            try reveal(element("noun-quiz-\(mode)", in: app), in: app).tap()
            XCTAssertTrue(app.navigationBars[title].exists)
            XCTAssertTrue(app.staticTexts["문제 1 / 10"].exists)
            let options = (0..<4).map { element("option-\($0)", in: app).label }
            XCTAssertEqual(Set(options).count, 4)
            XCTAssertEqual(element("practice-hebrew", in: app).exists, mode == "plural")
            app.navigationBars.buttons.firstMatch.tap()
        }

        try reveal(element("noun-quiz-ending", in: app), in: app).tap()
        let types = [
            "מֶלֶךְ": "남성 단수", "בֵּן": "남성 단수", "ִים": "남성 복수", "וֹת": "여성 복수",
            "ָה": "여성 단수", "ֶת": "여성 단수", "ַת": "여성 단수",
            "ִית": "여성 단수", "וּת": "여성 단수", "ַיִם": "쌍수",
        ]
        let submit = element("submit-answer", in: app)
        let feedback = element("practice-feedback", in: app)
        for index in 0..<10 {
            XCTAssertTrue(app.staticTexts["문제 \(index + 1) / 10"].exists)
            let ending = element("practice-hebrew", in: app).label
            let answer = try XCTUnwrap(types[ending])
            let options = (0..<4).map { element("option-\($0)", in: app) }
            let choice = try XCTUnwrap(options.first { ($0.label == answer) == (index != 0) })
            choice.tap()
            XCTAssertEqual(submit.label, "정답 확인")
            submit.tap()
            XCTAssertTrue(feedback.label.hasPrefix(index == 0 ? "오답" : "정답"))
            if index == 0 { attachScreenshot(of: app, named: "4장 · 어미 문제") }
            element("continue-answer", in: app).tap()
        }
        XCTAssertEqual(element("result-score", in: app).label.replacingOccurrences(of: " ", with: ""), "9/10")
        try reveal(element("review-missed", in: app), in: app).tap()
        XCTAssertTrue(app.navigationBars["어미로 성·수 맞히기"].exists)
        XCTAssertTrue(app.staticTexts["문제 1 / 1"].exists)
        let answer = try XCTUnwrap(types[element("practice-hebrew", in: app).label])
        let options = (0..<4).map { element("option-\($0)", in: app) }
        try XCTUnwrap(options.first { $0.label == answer }).tap()
        submit.tap()
        element("continue-answer", in: app).tap()
        XCTAssertEqual(element("result-score", in: app).label.replacingOccurrences(of: " ", with: ""), "1/1")
        try reveal(element("retry-practice", in: app), in: app).tap()
        XCTAssertTrue(app.staticTexts["문제 1 / 10"].exists)
        app.terminate()
        app.launch()
        app.tabBars.buttons["문법"].tap()
        XCTAssertEqual(element("chapter-4", in: app).value as? String, "진도율 100%")
    }

    @MainActor
    func testNounDualFormsAndRetry() throws {
        let app = launchIsolatedApp()
        try openNounChapter(in: app)
        try reveal(element("chapter-grammar", in: app), in: app).tap()
        _ = try reveal(app.staticTexts["날의 단수·복수·쌍수"], in: app)
        XCTAssertTrue(app.staticTexts["요마임 · 이틀"].exists)
        attachScreenshot(of: app, named: "4장 · 쌍수 비교")
        app.navigationBars.buttons.firstMatch.tap()

        try reveal(element("noun-quiz-dual", in: app), in: app).tap()
        XCTAssertTrue(app.navigationBars["쌍수 구별"].exists)
        let submit = element("submit-answer", in: app)
        let feedback = element("practice-feedback", in: app)
        let ending = "ַיִם".unicodeScalars
        var answers = Set<String>()
        for index in 0..<10 {
            XCTAssertTrue(app.staticTexts["문제 \(index + 1) / 10"].exists)
            let options = (0..<4).map { element("option-\($0)", in: app) }
            let matching = options.filter {
                let scalars = $0.label.unicodeScalars.filter { $0.value != 0x05BC }
                return scalars.suffix(ending.count).elementsEqual(ending)
            }
            XCTAssertEqual(matching.count, 1)
            let option = try XCTUnwrap(matching.first)
            XCTAssertTrue(answers.insert(option.label).inserted)
            option.tap()
            submit.tap()
            XCTAssertTrue(feedback.label.hasPrefix("정답"))
            if index == 0 { attachScreenshot(of: app, named: "4장 · 쌍수 문제") }
            element("continue-answer", in: app).tap()
        }
        XCTAssertEqual(element("result-score", in: app).label.replacingOccurrences(of: " ", with: ""), "10/10")
        try reveal(element("retry-practice", in: app), in: app).tap()
        XCTAssertTrue(app.navigationBars["쌍수 구별"].exists)
        XCTAssertTrue(app.staticTexts["문제 1 / 10"].exists)
    }

    @MainActor
    func testIrregularNounReferenceAndCopy() throws {
        let app = launchIsolatedApp()
        try openNounChapter(in: app)
        let irregular = try reveal(element("noun-irregular-link", in: app), in: app)
        let learning = element("chapter-learning", in: app)
        XCTAssertLessThan(irregular.frame.midY, learning.frame.midY)
        irregular.tap()
        XCTAssertTrue(app.navigationBars["불규칙 명사 정리"].exists)
        XCTAssertTrue(app.staticTexts["단수와 복수 비교"].exists)
        let singular = app.staticTexts["단수"].firstMatch
        let plural = app.staticTexts["복수"].firstMatch
        XCTAssertTrue(singular.isHittable)
        XCTAssertTrue(plural.isHittable)
        XCTAssertLessThan(plural.frame.maxX, app.frame.maxX)
        attachScreenshot(of: app, named: "4장 · 불규칙 명사 정리")
        app.navigationBars.buttons.firstMatch.tap()

        try reveal(learning, in: app).tap()
        let hebrew = app.descendants(matching: .any).matching(identifier: "example-text").firstMatch
        try reveal(hebrew, in: app).doubleTap()
        XCTAssertTrue(element("example-copied", in: app).exists)
        XCTAssertFalse(element("copy-example", in: app).exists)
        app.navigationBars.buttons.firstMatch.tap()

    }

    @MainActor
    private func openNounChapter(in app: XCUIApplication) throws {
        app.tabBars.buttons["문법"].tap()
        let chapter = try reveal(element("chapter-4", in: app), in: app)
        if chapter.frame.midY > app.frame.maxY - 120 {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.80))
                .press(forDuration: 0.08,
                       thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.56)))
        }
        chapter.tap()
    }

    @MainActor
    private func launchIsolatedApp(noHebrewVoice: Bool = false) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment["STUDY_TEST_DEFAULTS"] = "StudyFlowTests.\(UUID().uuidString)"
        if noHebrewVoice { app.launchEnvironment["STUDY_TEST_NO_HEBREW_VOICE"] = "1" }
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
