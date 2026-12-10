import Foundation

struct VocabularyWord: Identifiable, Codable, Hashable {
    let id: String
    let hebrew: String
    let meaning: String
    let chapter: Int?

    var displayedMeaning: String { meaning.isEmpty ? "뜻 미입력" : meaning }
}

struct PersonalVocabulary {
    private(set) var words: [VocabularyWord]

    init(storage: Data) throws {
        words = storage.isEmpty ? [] : try JSONDecoder().decode([VocabularyWord].self, from: storage)
    }

    mutating func add(_ drafts: [VocabularyDraft]) -> Int {
        var existing = Set(words.map { Spelling(hebrew: $0.hebrew, meaning: $0.meaning) })
        let additions = drafts.compactMap { draft -> VocabularyWord? in
            let spelling = Spelling(hebrew: draft.hebrew, meaning: draft.meaning)
            guard spelling.isValid, existing.insert(spelling).inserted else { return nil }
            return VocabularyWord(
                id: "personal-\(UUID().uuidString)",
                hebrew: spelling.hebrew,
                meaning: spelling.meaning,
                chapter: nil
            )
        }
        words.append(contentsOf: additions)
        return additions.count
    }

    mutating func update(_ id: VocabularyWord.ID, hebrew: String, meaning: String) throws {
        let spelling = Spelling(hebrew: hebrew, meaning: meaning)
        guard spelling.isValid else { throw EditError.invalidSpelling }
        guard let index = words.firstIndex(where: { $0.id == id }) else { throw EditError.missingWord }
        guard !words.contains(where: { $0.id != id && Spelling(hebrew: $0.hebrew, meaning: $0.meaning) == spelling })
        else { throw EditError.duplicate }

        words[index] = VocabularyWord(id: id, hebrew: spelling.hebrew, meaning: spelling.meaning, chapter: nil)
    }

    mutating func remove(_ id: VocabularyWord.ID) {
        words.removeAll { $0.id == id }
    }

    func encoded() throws -> Data {
        try JSONEncoder().encode(words)
    }

    static func isValidHebrew(_ hebrew: String) -> Bool {
        Spelling(hebrew: hebrew, meaning: "").isValid
    }

    private struct Spelling: Hashable {
        let hebrew: String
        let meaning: String

        init(hebrew: String, meaning: String) {
            self.hebrew = Self.normalize(hebrew)
            self.meaning = Self.normalize(meaning)
        }

        var isValid: Bool {
            hebrew.decomposedStringWithCompatibilityMapping.unicodeScalars.contains {
                (0x05D0...0x05EA).contains($0.value)
            }
        }

        private static func normalize(_ value: String) -> String {
            value.trimmingCharacters(in: .whitespacesAndNewlines).precomposedStringWithCanonicalMapping
        }
    }

    enum EditError: LocalizedError {
        case invalidSpelling, missingWord, duplicate

        var errorDescription: String? {
            switch self {
            case .invalidSpelling: "히브리어 표기를 입력해 주세요."
            case .missingWord: "내 단어 목록에서 이 단어를 찾을 수 없습니다."
            case .duplicate: "같은 표기와 뜻의 단어가 이미 있습니다."
            }
        }
    }
}

enum VocabularyRating: String, Codable {
    case remembered
    case needsReview

    var label: String {
        switch self {
        case .remembered: "기억한 단어"
        case .needsReview: "다시 볼 단어"
        }
    }
}

struct VocabularyProgress: Codable {
    private(set) var ratings: [VocabularyWord.ID: VocabularyRating] = [:]

    init(storage: Data) throws {
        self = storage.isEmpty ? Self() : try JSONDecoder().decode(Self.self, from: storage)
    }

    private init() {}

    func reviewWords(from words: [VocabularyWord]) -> [VocabularyWord] {
        words.filter { ratings[$0.id] == .needsReview }
            + words.filter { ratings[$0.id] == .remembered }
    }

    func storageByRecording(_ rating: VocabularyRating, for word: VocabularyWord) -> Data? {
        var updated = self
        updated.ratings[word.id] = rating
        return try? JSONEncoder().encode(updated)
    }

    func storageByRemoving(_ id: VocabularyWord.ID) -> Data? {
        var updated = self
        updated.ratings[id] = nil
        return try? JSONEncoder().encode(updated)
    }
}
