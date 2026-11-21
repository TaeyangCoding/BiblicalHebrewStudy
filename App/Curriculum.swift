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
        Part(1, "글자에서 낱말로", startingAt: 1, [
            "자음 읽기와 끝글자", "모음 부호 읽기", "음절을 나누어 읽기"
        ]),
        Part(2, "낱말에서 구절로", startingAt: 4, [
            "명사의 성과 수", "정관사와 연결하는 바브", "전치사와 목적어 표지", "형용사의 수식과 서술",
            "사람과 대상을 가리키는 말", "단어에 붙는 대명사", "명사 사이의 연계", "수량과 순서"
        ]),
        Part(3, "동사로 문장 읽기", startingAt: 12, [
            "동사의 어근과 어간", "칼 완료형의 기본 변화", "칼 완료형의 불규칙 형태", "칼 미완료형의 기본 변화",
            "칼 미완료형의 불규칙 형태", "이야기를 잇는 동사", "명령과 권유", "동사에 붙는 목적어",
            "부정사 연계형이 이끄는 구", "부정사 절대형과 강조", "분사로 나타낸 동작과 상태", "동사문과 명사문"
        ]),
        Part(4, "어간을 비교해 읽기", startingAt: 24, [
            "니팔의 형태와 의미", "약근을 가진 니팔", "피엘의 형태와 의미", "푸알의 형태와 의미",
            "약근을 가진 피엘과 푸알", "피엘과 푸알 대조 읽기", "히필의 형태와 의미", "호팔의 형태와 의미",
            "약근을 가진 히필과 호팔", "히필과 호팔 대조 읽기", "히트파엘의 형태와 의미", "비슷한 어간 구별하기"
        ]),
        Part(5, "성서 본문 읽기", startingAt: 36, ["한 문단의 형태와 문맥 살피기"])
    ]

    static let chapters = all.flatMap(\.chapters)
    static let availableChapters = chapters.filter { $0.lesson != nil }
}

struct Lesson {
    let concepts: [String]
    let examples: [Example]
    let questions: [Question]

    struct BibleReference {
        enum Book {
            case genesis, exodus, deuteronomy, psalms, proverbs

            var title: String {
                switch self {
                case .genesis: "창세기"
                case .exodus: "출애굽기"
                case .deuteronomy: "신명기"
                case .psalms: "시편"
                case .proverbs: "잠언"
                }
            }

            var sefariaName: String {
                switch self {
                case .genesis: "Genesis"
                case .exodus: "Exodus"
                case .deuteronomy: "Deuteronomy"
                case .psalms: "Psalms"
                case .proverbs: "Proverbs"
                }
            }
        }

        let book: Book
        let chapter: Int
        let verse: Int

        init(_ book: Book, _ chapter: Int, _ verse: Int) {
            self.book = book
            self.chapter = chapter
            self.verse = verse
        }

        var label: String { "\(book.title) \(chapter):\(verse)" }

        // Sefaria is a reading link. The app transcribes its excerpts from the
        // public-domain Westminster Leningrad Codex.
        var url: URL? {
            URL(string: "https://www.sefaria.org/\(book.sefariaName).\(chapter).\(verse)?lang=he")
        }
    }

    struct Example {
        let hebrew: String
        let meaning: String
        let analysis: String
        var verse: BibleReference? = nil

        var reference: String { verse?.label ?? "형태 연습" }
        var source: URL? { verse?.url }

        static let openingVerse = Example(
            hebrew: "בְּרֵאשִׁית בָּרָא אֱלֹהִים אֵת הַשָּׁמַיִם וְאֵת הָאָרֶץ׃",
            meaning: "맨 처음에 하나님이 하늘과 땅을 지으셨다.",
            analysis: "두 목적어는 각각 אֵת 표지를 갖고 있습니다. 두 번째 것 앞의 וְ가 앞뒤를 잇습니다.",
            verse: .init(.genesis, 1, 1)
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
