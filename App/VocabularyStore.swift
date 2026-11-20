import Foundation

struct VocabularyWord: Identifiable, Codable, Hashable {
    let id: String
    let hebrew: String
    let meaning: String
    let chapter: Int?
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

    init(storage: Data) {
        self = (try? JSONDecoder().decode(Self.self, from: storage)) ?? Self()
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
}
