enum NounForm: String, CaseIterable {
    case masculineSingular = "남성 단수"
    case masculinePlural = "남성 복수"
    case feminineSingular = "여성 단수"
    case femininePlural = "여성 복수"

    var typicalEndings: [String] {
        switch self {
        case .masculineSingular: []
        case .masculinePlural: ["ִים"]
        case .feminineSingular: ["ָה", "ֶת", "ַת", "ִית", "וּת"]
        case .femininePlural: ["וֹת"]
        }
    }
}

struct NounEndingExample {
    let form: NounForm
    let hebrew: String
    let reading: String
    let meaning: String
    let ending: String

    var endingStart: Int? { Self.endingStart(in: hebrew, ending: ending) }

    static func endingStart(in hebrew: String, ending: String) -> Int? {
        guard !ending.isEmpty, hebrew.unicodeScalars.suffix(ending.unicodeScalars.count)
            .elementsEqual(ending.unicodeScalars) else { return nil }
        return hebrew.unicodeScalars.count - ending.unicodeScalars.count
    }

    static let all: [Self] = [
        .init(form: .masculineSingular, hebrew: "מֶלֶךְ", reading: "멜레흐", meaning: "왕", ending: ""),
        .init(form: .masculinePlural, hebrew: "מְלָכִים", reading: "멜라힘", meaning: "왕들", ending: "ִים"),
        .init(form: .feminineSingular, hebrew: "מִשְׁפָּחָה", reading: "미쉬파하", meaning: "가족", ending: "ָה"),
        .init(form: .femininePlural, hebrew: "מִשְׁפָּחוֹת", reading: "미쉬파호트", meaning: "가족들", ending: "וֹת"),
    ]
}

enum NounQuizMode: String, CaseIterable, Codable, Hashable {
    case ending, singular, plural

    var title: String {
        switch self {
        case .ending: "어미로 성·수 맞히기"
        case .singular: "단수 찾기"
        case .plural: "단수에서 복수 고르기"
        }
    }

    var description: String {
        switch self {
        case .ending: "단어 기본형과 어미로 성과 수 고르기"
        case .singular: "네 형태 중 단수 하나 고르기"
        case .plural: "제시된 단어의 복수형 고르기"
        }
    }

    func makeQuestions() -> [Lesson.Question] {
        let positions = Array(0..<4).shuffled()
        let answerPositions = (0..<10).map { positions[$0 % 4] }.shuffled()

        switch self {
        case .ending:
            let words = Self.pairs.filter { $0.gender == .masculine }.prefix(2).map { pair in
                (form: NounForm.masculineSingular, hebrew: pair.singular,
                 prompt: "이 단어의 기본형은 무슨 성과 수일까요?",
                 explanation: "\(pair.singular)는 ‘\(pair.meaning)’을 뜻하는 남성 단수 명사입니다.")
            }
            let forms = NounForm.allCases + [.masculinePlural]
            let endings = forms.flatMap { form in
                form.typicalEndings.map { ending in
                    (form: form, hebrew: ending, prompt: "기본형에서 이 어미는 어느 성과 수에 해당하나요?",
                     explanation: "이 모양은 \(form.rawValue)의 대표적인 기본 어미입니다.")
                }
            }
            return zip((words + endings).shuffled(), answerPositions).map { item, position in
                let wrong = NounForm.allCases.filter { $0 != item.form }.map(\.rawValue)
                return question(item.prompt, item.hebrew, answer: item.form.rawValue,
                                distractors: wrong, position: position, explanation: item.explanation)
            }
        case .singular, .plural:
            return zip(Self.pairs.shuffled(), answerPositions).map { pair, position in
                let otherPlurals = Self.pairs.filter { $0.singular != pair.singular }.map(\.plural)
                let distractors = self == .singular
                    ? [pair.plural] + Array(otherPlurals.shuffled().prefix(2))
                    : Array(otherPlurals.shuffled().prefix(3))
                let explanation = "\(pair.singular)는 ‘\(pair.meaning)’의 \(pair.gender.rawValue) 단수이고, 복수는 \(pair.plural)입니다."
                return question(self == .singular ? "다음 중 단수 형태는?" : "이 단어의 복수형은?",
                                self == .singular ? nil : pair.singular,
                                answer: self == .singular ? pair.singular : pair.plural,
                                distractors: distractors, position: position, explanation: explanation)
            }
        }
    }

    private func question(_ prompt: String, _ hebrew: String?, answer: String, distractors: [String],
                          position: Int, explanation: String) -> Lesson.Question {
        var options = distractors.shuffled()
        options.insert(answer, at: position)
        return Lesson.Question(prompt, hebrew, options, correct: position, explanation)
    }

    private struct Pair {
        enum Gender: String {
            case masculine = "남성"
            case feminine = "여성"
        }

        let singular: String
        let plural: String
        let meaning: String
        let gender: Gender

        init(_ singular: String, _ plural: String, _ meaning: String, _ gender: Gender) {
            self.singular = singular
            self.plural = plural
            self.meaning = meaning
            self.gender = gender
        }
    }

    // Absolute singular and plural spellings checked in the Westminster Leningrad Codex.
    private static let pairs: [Pair] = [
        .init("מֶלֶךְ", "מְלָכִים", "왕", .masculine),
        .init("בֵּן", "בָּנִים", "아들", .masculine),
        .init("יוֹם", "יָמִים", "날", .masculine),
        .init("יָם", "יַמִּים", "바다", .masculine),
        .init("מַלְאָךְ", "מַלְאָכִים", "전령", .masculine),
        .init("בַּת", "בָּנוֹת", "딸", .feminine),
        .init("עִיר", "עָרִים", "도시", .feminine),
        .init("אֶרֶץ", "אֲרָצוֹת", "땅", .feminine),
        .init("תּוֹרָה", "תּוֹרֹת", "율법, 가르침", .feminine),
        .init("מִשְׁפָּחָה", "מִשְׁפָּחוֹת", "가족", .feminine),
    ]
}
