import Foundation

struct Chapter: Identifiable {
    let id: Int
    let title: String

    var label: String { "\(id)장 \(title)" }
    var lesson: Lesson? { Lesson.content[id] }
}

struct Part: Identifiable {
    let id: Int
    let title: String
    let chapters: [Chapter]

    var label: String { "제\(id)부 · \(title)" }

    init(_ id: Int, _ title: String, startingAt first: Int, _ chapterTitles: [String]) {
        self.id = id
        self.title = title
        self.chapters = chapterTitles.enumerated().map {
            Chapter(id: first + $0.offset, title: $0.element)
        }
    }

    static let all: [Part] = [
        Part(1, "히브리어 쓰기의 기초", startingAt: 1, [
            "히브리어 알파벳", "히브리어 모음", "음절 구분과 발음"
        ]),
        Part(2, "히브리어 명사와 명사류의 기초", startingAt: 4, [
            "히브리어 명사", "정관사와 접속사", "히브리어 전치사", "히브리어 형용사",
            "히브리어 대명사", "히브리어 인칭 대명사 접미사", "히브리어 연계형 사슬", "히브리어 숫자"
        ]),
        Part(3, "히브리어 동사와 칼 어간", startingAt: 12, [
            "히브리어 동사 서론", "칼 완료 강동사", "칼 완료 약동사", "칼 미완료 강동사",
            "칼 미완료 약동사", "바브 연속법", "칼 명령", "동사의 대명사 접미사",
            "칼 부정사 연계형", "칼 부정사 절대형", "칼 분사", "문장 통사론"
        ]),
        Part(4, "파생 어간", startingAt: 24, [
            "니팔 어간: 강동사", "니팔 어간: 약동사", "히필 어간: 강동사", "히필 어간: 약동사", "호팔 어간: 강동사", "호팔 어간: 약동사",
            "피엘 어간: 강동사", "피엘 어간: 약동사", "푸알 어간: 강동사", "푸알 어간: 약동사", "히트파엘 어간: 강동사", "히트파엘 어간: 약동사"
        ]),
        Part(5, "히브리어 성서 읽기와 연구", startingAt: 36, ["히브리어 성서 입문"])
    ]

    static let chapters = all.flatMap(\.chapters)
    static let availableChapters = chapters.filter { $0.lesson != nil }
}

struct Lesson {
    let concepts: [String]
    let examples: [Example]
    let questions: [Question]

    struct Example {
        let hebrew: String
        let meaning: String
        let analysis: String
        var genesis: String? = nil

        var reference: String {
            genesis.map { "창세기 " + $0.replacingOccurrences(of: ".", with: ":") } ?? "형태 연습"
        }

        var source: URL? {
            genesis.flatMap { URL(string: "https://www.sefaria.org/Genesis.\($0)?lang=he") }
        }

        static let openingVerse = Example(
            hebrew: "בְּרֵאשִׁית בָּרָא אֱלֹהִים אֵת הַשָּׁמַיִם וְאֵת הָאָרֶץ׃",
            meaning: "태초에 하나님이 하늘과 땅을 창조하셨다.",
            analysis: "הַשָּׁמַיִם과 הָאָרֶץ에 각각 정관사가 붙어 있습니다. וְאֵת의 וְ는 두 목적어를 이어 줍니다.",
            genesis: "1.1"
        )
    }

    struct Question {
        let prompt: String
        let hebrew: String?
        let options: [String]
        let correct: Int
        let explanation: String

        init(_ prompt: String, _ hebrew: String? = nil, _ options: [String], correct: Int, _ explanation: String) {
            self.prompt = prompt
            self.hebrew = hebrew
            self.options = options
            self.correct = correct
            self.explanation = explanation
        }
    }
}

struct Attempt: Codable, Hashable, Identifiable {
    let id: UUID
    let chapter: Int
    let date: Date
    let answers: [Int]
    let questions: [GradedQuestion]

    init(chapter: Int, answers: [Int], questions: [Lesson.Question]) {
        self.id = UUID()
        self.chapter = chapter
        self.date = Date()
        self.answers = answers
        self.questions = questions.map(GradedQuestion.init)
    }

    var score: Int {
        zip(answers, questions).filter { $0.0 == $0.1.correct }.count
    }

    // Keep the questions as answered so later content edits cannot change past results.
    struct GradedQuestion: Codable, Hashable {
        let prompt: String
        let hebrew: String?
        let options: [String]
        let correct: Int
        let explanation: String

        init(_ question: Lesson.Question) {
            prompt = question.prompt
            hebrew = question.hebrew
            options = question.options
            correct = question.correct
            explanation = question.explanation
        }
    }
}
