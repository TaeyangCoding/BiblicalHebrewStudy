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
        var pronunciation: String? = nil

        var reference: String { verse?.label ?? "형태 연습" }
        var source: URL? { verse?.url }

        static let openingVerse = Example(
            hebrew: "בְּרֵאשִׁית בָּרָא אֱלֹהִים אֵת הַשָּׁמַיִם וְאֵת הָאָרֶץ׃",
            meaning: "맨 처음에 하나님이 하늘과 땅을 지으셨다.",
            analysis: "두 목적어는 각각 אֵת 표지를 갖고 있습니다. 두 번째 것 앞의 וְ가 앞뒤를 잇습니다.",
            verse: .init(.genesis, 1, 1)
        )
    }

    // Recover display metadata from the authored question or its practice form.
    // Saved attempts keep their original text and answer choices.
    static func chapterTwoVowelOffset(prompt: String, hebrew: String?) -> Int? {
        guard let hebrew else { return nil }
        if let vowel = HebrewVowel.all.first(where: { $0.display == hebrew }) {
            return vowel.displayVowelOffset
        }
        if let question = content[2]?.questions.first(where: { $0.prompt == prompt && $0.hebrew == hebrew }) {
            return question.vowelOffset
        }
        switch (prompt, hebrew) {
        case ("이 단어에서 o 계열 모음을 나타내는 표기는 무엇인가요?", "אוֹר"): return 2
        case ("자음 아래의 점 하나는 어떤 모음인가요?", "בִ"): return 1
        case ("슈렉은 어느 쪽에 있나요?", "וֹ וּ"): return 4
        default: return nil
        }
    }

    struct Question {
        let prompt: String
        let hebrew: String?
        let options: [String]
        let correct: Int
        let explanation: String
        // Zero-based Unicode scalar offset in hebrew, in logical reading order.
        let vowelOffset: Int?

        init(_ prompt: String, _ hebrew: String? = nil, _ options: [String], correct: Int, _ explanation: String,
             vowelOffset: Int? = nil) {
            self.prompt = prompt
            self.hebrew = hebrew
            self.options = options
            self.correct = correct
            self.explanation = explanation
            self.vowelOffset = vowelOffset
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

struct StudyPracticeOrder {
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

struct HebrewVowel: Identifiable {
    enum Sound: String, CaseIterable {
        case a, e, i, o, u

        var korean: String {
            switch self {
            case .a: "아"
            case .e: "에"
            case .i: "이"
            case .o: "오"
            case .u: "우"
            }
        }
    }

    enum Category: String, CaseIterable {
        case long = "장모음", short = "단모음", reduced = "축약 모음"
    }

    let name: String
    let example: String
    let sound: Sound
    let category: Category
    let pronunciation: String
    let usesVowelLetter: Bool
    let exampleVowelOffset: Int
    let recallExplanation: String?
    let explanation: String
    let word: String?
    let context: String?
    var id: String { name }

    private init(_ name: String, _ example: String, _ sound: Sound, _ category: Category, _ explanation: String,
                 word: String? = nil, context: String? = nil,
                 pronunciation: String? = nil, usesVowelLetter: Bool = false,
                 exampleVowelOffset: Int = 1, recallExplanation: String? = nil) {
        self.name = name
        self.example = example
        self.sound = sound
        self.category = category
        self.pronunciation = pronunciation ?? sound.korean
        self.usesVowelLetter = usesVowelLetter
        self.exampleVowelOffset = exampleVowelOffset
        self.recallExplanation = recallExplanation
        self.explanation = explanation
        self.word = word
        self.context = context
    }

    var display: String { word ?? example }
    var displayVowelOffset: Int { word == nil ? exampleVowelOffset : 1 }
    var answer: String { "\(name) · \(sound.rawValue) 계열 · \(pronunciation) · \(category.rawValue). \(explanation)" }

    // Keep the practice order while the reference screen groups the forms by type.
    static let all: [Self] = [
        .init("파타흐", "אַ", .a, .short, "글자 아래 짧은 가로획으로 표시합니다."),
        .init("카메츠", "אָ", .a, .long, "이 단어의 강세 있는 닫힌 음절에서 아 계열입니다.",
              word: "יָד", context: "‘손’을 뜻하는 이 단어의 첫 모음을 보세요."),
        .init("세골", "אֶ", .e, .short, "글자 아래 점 세 개가 삼각형을 이룹니다."),
        .init("체레", "אֵ", .e, .long, "글자 아래 두 점이 가로로 나란합니다."),
        .init("히렉", "אִ", .i, .short, "입문 분류표에서 아래 점 한 개로 적는 기본 히렉을 이렇게 익힙니다."),
        .init("히렉-요드", "אִי", .i, .long, "아래 점과 요드가 함께 이 계열 소리를 표시합니다.", usesVowelLetter: true),
        .init("홀렘", "אֹ", .o, .long, "글자 위의 점이 오 계열 모음입니다."),
        .init("홀렘-바브", "אוֹ", .o, .long, "이 표기에서는 바브 위의 점이 오 계열을 나타냅니다.", usesVowelLetter: true, exampleVowelOffset: 2),
        .init("카메츠-하투프", "אׇ", .o, .short, "‘지혜’의 첫 음절에서 오 계열입니다. 카메츠와 같은 부호로 적는 판본에서는 음절과 강세를 함께 봅니다.",
              word: "חׇכְמָה", context: "‘지혜’를 뜻하는 이 단어의 첫 모음을 보세요.",
              recallExplanation: "첫 음절 חׇכְ(호크)는 자음으로 끝나고 강세가 없어서, 첫 모음을 ‘아’가 아니라 ‘오’로 읽어요."),
        .init("키부츠", "אֻ", .u, .short, "글자 아래 점 세 개가 비스듬히 놓입니다."),
        .init("슈렉", "אוּ", .u, .long, "이 표기에서는 바브 가운데 점이 우 계열 모음을 나타냅니다.", usesVowelLetter: true, exampleVowelOffset: 2),
        .init("하테프-파타흐", "אֲ", .a, .reduced, "a 계열의 축약 모음입니다. 한글로는 짧은 ‘어’에 가깝습니다.", pronunciation: "어"),
        .init("하테프-세골", "אֱ", .e, .reduced, "쉐바와 세골이 나란히 붙어 에 계열을 나타냅니다."),
        .init("하테프-카메츠", "אֳ", .o, .reduced, "쉐바와 카메츠가 나란히 붙은 오 계열 축약 모음입니다.")
    ]
}

enum VowelQuizMode: String, Codable, Hashable {
    case sound, name, category, wordPronunciation

    var title: String {
        switch self {
        case .sound: "한글 소리 고르기"
        case .name: "모음 이름 맞히기"
        case .category: "모음 분류 맞히기"
        case .wordPronunciation: "단어 발음 고르기"
        }
    }

    var prompt: String {
        switch self {
        case .sound: "어떤 한글 소리에 가장 가까운가요?"
        case .name: "이 모음 표기의 이름은 무엇인가요?"
        case .category: "입문 문법에서 어느 분류에 속하나요?"
        case .wordPronunciation: "이 단어의 발음은?"
        }
    }

    func makeQuestions() -> [Lesson.Question] {
        let answerField: KeyPath<HebrewVowel, String>
        switch self {
        case .sound: answerField = \.pronunciation
        case .name: answerField = \.name
        case .category: answerField = \.category.rawValue
        case .wordPronunciation: return WordPronunciationQuiz.makeQuestions(prompt: prompt)
        }

        let possibleOptions = Array(Set(HebrewVowel.all.map { $0[keyPath: answerField] }))
        return HebrewVowel.all.shuffled().map { vowel in
            let answer = vowel[keyPath: answerField]
            var options = Array(possibleOptions.filter { $0 != answer }.shuffled().prefix(3))
            let correct = Int.random(in: 0...options.count)
            options.insert(answer, at: correct)
            let questionPrompt = vowel.context.map { "\(prompt) \($0)" } ?? prompt
            return Lesson.Question(questionPrompt, vowel.display, options, correct: correct, vowel.answer,
                                   vowelOffset: vowel.displayVowelOffset)
        }
    }
}

enum WordPronunciationQuiz {
    // Each set changes one vowel sound in the card's Hangul reading.
    private static let distractors: [(VocabularyWord.ID, [String])] = [
        ("eretz", ["에라츠", "에로츠", "에리츠"]),
        ("melekh", ["멜라흐", "멜로흐", "멜리흐"]),
        ("ben", ["반", "본", "빈"]),
        ("derekh", ["다레흐", "도레흐", "두레흐"]),
        ("or", ["아르", "우르", "이르"]),
        ("mayim", ["메임", "모임", "무임"]),
        ("ruach", ["라아흐", "로아흐", "리아흐"]),
        ("kodesh", ["카데쉬", "쿠데쉬", "키데쉬"]),
        ("sur", ["사르", "소르", "시르"]),
        ("shalom", ["샬람", "샬룸", "샬림"]),
        ("mizmor", ["마즈모르", "메즈모르", "무즈모르"]),
        ("banim", ["바남", "바놈", "바눔"]),
        ("banot", ["바나트", "바누트", "바니트"]),
        ("et", ["아트", "오트", "이트"]),
        ("tov", ["타브", "투브", "티브"]),
        ("gadol", ["가달", "가둘", "가딜"]),
        ("mi", ["마", "모", "무"]),
        ("atah", ["아테", "아토", "아투"]),
        ("anokhi", ["아나히", "아누히", "아네히"]),
        ("bara", ["바로", "바루", "바리"]),
    ]

    private static let items = distractors.compactMap { id, options -> (VocabularyWord, String, [String])? in
        guard let word = VocabularyWord.starterWords.first(where: { $0.id == id }),
              let reading = VocabularyWord.studyHangulPronunciations[id],
              Set([reading] + options).count == 4 else { return nil }
        return (word, reading, options)
    }

    static var count: Int { items.count }

    static func makeQuestions(prompt: String) -> [Lesson.Question] {
        items.shuffled().map { word, reading, distractors in
            var choices = distractors.shuffled()
            let correct = Int.random(in: 0...choices.count)
            choices.insert(reading, at: correct)
            return Lesson.Question(prompt, word.hebrew, choices, correct: correct, "뜻 · \(word.displayedMeaning)")
        }
    }
}

struct Attempt: Codable, Hashable, Identifiable {
    static func history(from data: Data) throws -> [Self] {
        guard !data.isEmpty else { return [] }
        return try JSONDecoder().decode([Self].self, from: data)
    }

    let id: UUID
    let chapter: Int
    let date: Date
    let answers: [Int]
    let questions: [GradedQuestion]
    let alphabetMode: AlphabetQuizMode?
    let alphabetGroup: AlphabetGroup?
    let vowelMode: VowelQuizMode?
    let nounMode: NounQuizMode?

    init(chapter: Int, answers: [Int], questions: [Lesson.Question],
         alphabetMode: AlphabetQuizMode? = nil, alphabetGroup: AlphabetGroup? = nil,
         vowelMode: VowelQuizMode? = nil, nounMode: NounQuizMode? = nil) {
        self.id = UUID()
        self.chapter = chapter
        self.date = Date()
        self.answers = answers
        self.questions = questions.map(GradedQuestion.init)
        self.alphabetMode = alphabetMode
        self.alphabetGroup = alphabetGroup
        self.vowelMode = vowelMode
        self.nounMode = nounMode
    }

    var score: Int {
        zip(answers, questions).filter { $0.0 == $0.1.correct }.count
    }

    private var supportsMissedPractice: Bool {
        alphabetMode != nil || vowelMode != nil || nounMode != nil
    }

    var missedPracticeQuestions: [Lesson.Question] {
        guard supportsMissedPractice else { return [] }
        return zip(answers, questions).compactMap { answer, question in
            guard answer != question.correct else { return nil }
            let order = question.options.indices.shuffled()
            guard let correct = order.firstIndex(of: question.correct) else { return nil }
            let vowelOffset = chapter == 2
                ? Lesson.chapterTwoVowelOffset(prompt: question.prompt, hebrew: question.hebrew) : nil
            return Lesson.Question(question.prompt, question.hebrew, order.map { question.options[$0] },
                                   correct: correct, question.explanation, vowelOffset: vowelOffset)
        }
    }

    var hasMissedPracticeQuestions: Bool {
        supportsMissedPractice && score < questions.count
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
