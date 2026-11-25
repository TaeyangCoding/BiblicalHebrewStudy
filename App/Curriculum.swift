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
            "히브리어 알파벳", "모음 부호 읽기", "음절을 나누어 읽기"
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

struct HebrewLetter: Identifiable {
    let glyph: String
    let name: String
    let spokenName: String
    let pronunciationHint: String?
    let final: String?
    var id: String { glyph }

    private init(_ glyph: String, _ name: String, _ spokenName: String,
                 final: String? = nil, pronunciationHint: String? = nil) {
        self.glyph = glyph
        self.name = name
        self.spokenName = spokenName
        self.pronunciationHint = pronunciationHint
        self.final = final
    }

    private static let shinForms: [Self] = [
        .init("שׂ", "신", "שִׂין"),
        .init("שׁ", "쉰", "שִׁין")
    ]

    var practiceForms: [Self] { glyph == "ש" ? Self.shinForms : [self] }

    // Basic consonants and final forms follow Barrick & Busenitz, chapter 1.
    static let all: [Self] = [
        .init("א", "알레프", "אָלֶף"), .init("ב", "베트", "בֵּית"), .init("ג", "기멜", "גִּימֶל"),
        .init("ד", "달레트", "דָּלֶת"), .init("ה", "헤", "הֵא"), .init("ו", "바브", "וָו"),
        .init("ז", "자인", "זַיִן"), .init("ח", "헤트", "חֵית"), .init("ט", "테트", "טֵית"),
        .init("י", "요드", "יוֹד"), .init("כ", "카프", "כָּף", final: "ך"), .init("ל", "라메드", "לָמֶד"),
        .init("מ", "멤", "מֵם", final: "ם"), .init("נ", "눈", "נוּן", final: "ן"), .init("ס", "사메크", "סָמֶךְ"),
        .init("ע", "아인", "עַיִן"), .init("פ", "페", "פֵּא", final: "ף"),
        .init("צ", "차데", "צָדִי", final: "ץ", pronunciationHint: "차디"),
        .init("ק", "코프", "קוֹף"), .init("ר", "레시", "רֵישׁ", pronunciationHint: "레쉬"),
        .init("ש", "쉰", "שִׁין"), .init("ת", "타브", "תָּו")
    ]
}

enum AlphabetGroup: String, CaseIterable, Codable, Hashable {
    case all, first, second, third, fourth

    private var range: Range<Int> {
        switch self {
        case .all: 0..<HebrewLetter.all.count
        case .first: 0..<5
        case .second: 5..<11
        case .third: 11..<17
        case .fourth: 17..<22
        }
    }

    var letters: [HebrewLetter] { Array(HebrewLetter.all[range]) }
    var practiceLetters: [HebrewLetter] { letters.flatMap(\.practiceForms) }
    var title: String {
        self == .all ? "전체 22자" : "\(range.lowerBound + 1)–\(range.upperBound)번째 글자"
    }
}

struct AlphabetPracticeOrder {
    enum Mode: String, CaseIterable {
        case ordered = "순서대로"
        case random = "무작위"
    }

    private(set) var mode = Mode.ordered
    private(set) var positions: [Int]

    init(count: Int) {
        positions = Array(0..<count)
    }

    mutating func select(_ mode: Mode, keeping count: Int) {
        guard self.mode != mode else { return }
        self.mode = mode
        let remaining = positions[count...]
        positions.replaceSubrange(count..., with: mode == .random ? remaining.shuffled() : remaining.sorted())
    }

    mutating func restart() {
        let initial = Array(positions.indices)
        positions = mode == .random ? initial.shuffled() : initial
    }
}

enum AlphabetQuizMode: String, Codable, Hashable, CaseIterable {
    case name, shape, listen

    var title: String {
        switch self {
        case .name: "이름 맞히기"
        case .shape: "모양 맞히기"
        case .listen: "이름 듣고 글자 고르기"
        }
    }

    private func prompt(for letter: HebrewLetter) -> String {
        switch self {
        case .name: "이 글자의 이름은 무엇인가요?"
        case .shape: letter.name
        case .listen: "들은 이름에 맞는 글자를 고르세요."
        }
    }

    func makeQuestions(group: AlphabetGroup = .all) -> [Lesson.Question] {
        let letters = self == .listen ? group.letters : group.practiceLetters
        return letters.shuffled().map { letter in
            var choices = Array(letters.filter { $0.id != letter.id }.shuffled().prefix(3))
            let correctIndex = Int.random(in: 0...choices.count)
            choices.insert(letter, at: correctIndex)
            return Lesson.Question(
                prompt(for: letter),
                self == .name ? letter.glyph : nil,
                choices.map { self == .name ? $0.name : $0.glyph },
                correct: correctIndex,
                "\(letter.glyph)는 \(letter.name)입니다."
            )
        }
    }
}

struct RecallRound<Item> {
    private(set) var items: [Item]
    private(set) var index = 0
    private(set) var missed: [Item] = []

    init(_ items: [Item]) {
        self.items = items
    }

    var current: Item? {
        items.indices.contains(index) ? items[index] : nil
    }

    mutating func grade(remembered: Bool) {
        guard let current else { return }
        if !remembered { missed.append(current) }
        index += 1
    }

    mutating func retryMissed() {
        guard current == nil, !missed.isEmpty else { return }
        items = missed.shuffled()
        index = 0
        missed = []
    }
}

struct HebrewVowel: Identifiable {
    enum Sound: String, CaseIterable {
        case a = "아", e = "에", i = "이", o = "오", u = "우"
    }

    enum Category: String, CaseIterable {
        case long = "장모음", short = "단모음", reduced = "축약 모음"
    }

    let name: String
    let example: String
    let sound: Sound
    let category: Category
    let explanation: String
    let word: String?
    let context: String?
    var id: String { name }

    private init(_ name: String, _ example: String, _ sound: Sound, _ category: Category, _ explanation: String,
                 word: String? = nil, context: String? = nil) {
        self.name = name
        self.example = example
        self.sound = sound
        self.category = category
        self.explanation = explanation
        self.word = word
        self.context = context
    }

    var display: String { word ?? example }
    var answer: String { "\(name) · \(sound.rawValue) 계열 · \(category.rawValue). \(explanation)" }

    // Introductory categories follow Barrick & Busenitz, chapters 2, 4 and 5.
    static let all: [Self] = [
        .init("파타흐", "אַ", .a, .short, "글자 아래 짧은 가로획으로 표시합니다."),
        .init("큰 카메츠", "אָ", .a, .long, "이 단어의 강세 있는 닫힌 음절에서 아 계열입니다.",
              word: "יָד", context: "‘손’을 뜻하는 이 단어의 첫 모음을 보세요."),
        .init("세골", "אֶ", .e, .short, "글자 아래 점 세 개가 삼각형을 이룹니다."),
        .init("체레", "אֵ", .e, .long, "글자 아래 두 점이 가로로 나란합니다."),
        .init("히렉", "אִ", .i, .short, "입문 분류표에서 아래 점 한 개로 적는 기본 히렉을 이렇게 익힙니다."),
        .init("히렉 요드", "אִי", .i, .long, "아래 점 다음에 요드가 모음 글자로 쓰인 예입니다."),
        .init("홀렘", "אֹ", .o, .long, "글자 위의 점이 오 계열 모음입니다."),
        .init("홀렘-바브", "אוֹ", .o, .long, "이 표기에서는 바브 위의 점이 오 계열을 나타냅니다."),
        .init("작은 카메츠", "אׇ", .o, .short, "‘지혜’의 첫 음절에서 오 계열입니다. 판본에 따라 큰 카메츠와 같은 모양으로 적히므로 단어와 음절을 함께 확인하세요.",
              word: "חׇכְמָה", context: "‘지혜’를 뜻하는 이 단어의 첫 모음을 보세요."),
        .init("키부츠", "אֻ", .u, .short, "글자 아래 점 세 개가 비스듬히 놓입니다."),
        .init("슈렉", "אוּ", .u, .long, "이 표기에서는 바브 가운데 점이 우 계열 모음을 나타냅니다."),
        .init("하타프 파타흐", "אֲ", .a, .reduced, "쉐바와 파타흐가 나란히 붙어 아 계열을 나타냅니다."),
        .init("하타프 세골", "אֱ", .e, .reduced, "쉐바와 세골이 나란히 붙어 에 계열을 나타냅니다."),
        .init("하타프 카메츠", "אֳ", .o, .reduced, "쉐바와 카메츠 모양이 나란히 붙은 오 계열입니다. 작은 카메츠와 별개입니다.")
    ]
}

enum VowelQuizMode: String, Codable, Hashable, CaseIterable {
    case sound, name, category

    var title: String {
        switch self {
        case .sound: "한글 소리 고르기"
        case .name: "모음 이름 맞히기"
        case .category: "모음 분류 맞히기"
        }
    }

    private var prompt: String {
        switch self {
        case .sound: "어떤 한글 소리에 가장 가까운가요?"
        case .name: "이 모음 표기의 이름은 무엇인가요?"
        case .category: "입문 문법에서 어느 분류에 속하나요?"
        }
    }

    func makeQuestions() -> [Lesson.Question] {
        HebrewVowel.all.shuffled().map { vowel in
            let answer: String
            let possibleOptions: [String]
            switch self {
            case .sound:
                answer = vowel.sound.rawValue
                possibleOptions = HebrewVowel.Sound.allCases.map(\.rawValue)
            case .name:
                answer = vowel.name
                possibleOptions = HebrewVowel.all.map(\.name)
            case .category:
                answer = vowel.category.rawValue
                possibleOptions = HebrewVowel.Category.allCases.map(\.rawValue)
            }
            var options = Array(possibleOptions.filter { $0 != answer }.shuffled().prefix(3))
            let correct = Int.random(in: 0...options.count)
            options.insert(answer, at: correct)
            let questionPrompt = vowel.context.map { "\(prompt) \($0)" } ?? prompt
            return Lesson.Question(questionPrompt, vowel.display, options, correct: correct, vowel.answer)
        }
    }
}

struct Attempt: Codable, Hashable, Identifiable {
    let id: UUID
    let chapter: Int
    let date: Date
    let answers: [Int]
    let questions: [GradedQuestion]
    let alphabetMode: AlphabetQuizMode?
    let alphabetGroup: AlphabetGroup?
    let vowelMode: VowelQuizMode?

    init(chapter: Int, answers: [Int], questions: [Lesson.Question],
         alphabetMode: AlphabetQuizMode? = nil, alphabetGroup: AlphabetGroup? = nil,
         vowelMode: VowelQuizMode? = nil) {
        self.id = UUID()
        self.chapter = chapter
        self.date = Date()
        self.answers = answers
        self.questions = questions.map(GradedQuestion.init)
        self.alphabetMode = alphabetMode
        self.alphabetGroup = alphabetGroup
        self.vowelMode = vowelMode
    }

    var score: Int {
        zip(answers, questions).filter { $0.0 == $0.1.correct }.count
    }

    var missedPracticeQuestions: [Lesson.Question] {
        guard alphabetMode != nil || vowelMode != nil else { return [] }
        return zip(answers, questions).compactMap { answer, question in
            guard answer != question.correct else { return nil }
            let order = question.options.indices.shuffled()
            guard let correct = order.firstIndex(of: question.correct) else { return nil }
            return Lesson.Question(question.prompt, question.hebrew, order.map { question.options[$0] },
                                   correct: correct, question.explanation)
        }
    }

    var hasMissedPracticeQuestions: Bool {
        (alphabetMode != nil || vowelMode != nil) && score < questions.count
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
