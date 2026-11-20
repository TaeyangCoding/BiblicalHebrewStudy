import SwiftUI

struct VocabularyScreen: View {
    @AppStorage("vocabularyProgressV1") private var storedProgress = Data()
    @State private var filter = VocabularyFilter.all

    private var words: [VocabularyWord] {
        filter == .mine ? [] : VocabularyWord.starterWords
    }

    var body: some View {
        StudyScroll {
            VStack(spacing: 12) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) { actions }
                    VStack(spacing: 12) { actions }
                }
                HStack(spacing: 6) {
                    ForEach(VocabularyFilter.allCases) { item in
                        Button {
                            filter = item
                        } label: {
                            Text(item.label)
                                .font(.subheadline.weight(.semibold))
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 8)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .foregroundStyle(filter == item ? StudyColor.accent : StudyColor.ink)
                                .background(
                                    filter == item ? StudyColor.leaf : StudyColor.surface,
                                    in: RoundedRectangle(cornerRadius: 10)
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("vocabulary-filter-\(item.rawValue)")
                        .accessibilityAddTraits(filter == item ? .isSelected : [])
                    }
                }
                .padding(4)
                .background(StudyColor.line, in: RoundedRectangle(cornerRadius: 14))
            }

            if words.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Label("아직 내 단어가 없습니다", systemImage: "bookmark")
                        .sectionTitle()
                        .accessibilityIdentifier("vocabulary-empty")
                    Text("기본 제공 단어에서 암기 연습을 시작할 수 있습니다.")
                        .foregroundStyle(.secondary)
                    Button("기본 제공 단어 보기") { filter = .basic }
                        .buttonStyle(.bordered)
                }
                .studyCard()
            } else {
                LazyVStack(alignment: .leading, spacing: 12) {
                    Text("기본 제공 단어").sectionTitle()
                    ForEach(words) { word in
                        VocabularyRow(word: word, identifier: "vocabulary-row-\(word.id)")
                    }
                }
            }
        }
        .navigationTitle("단어")
    }

    @ViewBuilder private var actions: some View {
        NavigationLink {
            VocabularyPracticeScreen(words: words, returnLabel: "단어 목록으로", storedProgress: $storedProgress)
        } label: {
            Text("암기 연습").fixedSize(horizontal: true, vertical: false)
        }
        .buttonStyle(RaisedAction())
        .disabled(words.isEmpty)
        .accessibilityIdentifier("vocabulary-practice")

        NavigationLink {
            VocabularyReviewScreen(storedProgress: $storedProgress)
        } label: {
            Label("복습", systemImage: "arrow.clockwise")
                .font(.headline)
                .fixedSize(horizontal: true, vertical: false)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.bordered)
        .accessibilityIdentifier("vocabulary-review")
    }
}

private enum VocabularyFilter: String, CaseIterable, Identifiable {
    case all, basic, mine

    var id: Self { self }

    var label: String {
        switch self {
        case .all: "전체"
        case .basic: "기본 제공"
        case .mine: "내 단어"
        }
    }
}

private struct VocabularyReviewScreen: View {
    @Binding var storedProgress: Data

    var body: some View {
        let progress = VocabularyProgress(storage: storedProgress)
        let words = progress.reviewWords(from: VocabularyWord.starterWords)
        StudyScroll {
            if words.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Label("복습할 단어가 없습니다", systemImage: "arrow.clockwise")
                        .sectionTitle()
                        .accessibilityIdentifier("vocabulary-review-empty")
                    Text("암기 연습에서 답을 표시한 단어가 여기에 나타납니다.")
                        .foregroundStyle(.secondary)
                }
                .studyCard()
            } else {
                Text("학습한 단어 복습").sectionTitle()
            }

            NavigationLink(words.isEmpty ? "단어 암기 연습 시작" : "복습 시작") {
                VocabularyPracticeScreen(
                    words: words.isEmpty ? VocabularyWord.starterWords : words,
                    returnLabel: "복습 목록으로",
                    storedProgress: $storedProgress
                )
            }
            .buttonStyle(RaisedAction())
            .accessibilityIdentifier("vocabulary-review-start")

            if !words.isEmpty {
                LazyVStack(spacing: 12) {
                    ForEach(words) { word in
                        VocabularyRow(
                            word: word,
                            rating: progress.ratings[word.id],
                            identifier: "vocabulary-review-row-\(word.id)"
                        )
                    }
                }
            }
        }
        .navigationTitle("단어 복습")
    }
}

private struct VocabularyRow: View {
    let word: VocabularyWord
    var rating: VocabularyRating? = nil
    let identifier: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                if let chapter = word.chapter {
                    Text("\(chapter)장")
                        .font(.caption.bold())
                        .foregroundStyle(StudyColor.accent)
                }
                HebrewText(value: word.hebrew, compact: true)
            }
            Text(word.meaning)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let rating {
                Label(rating.label, systemImage: rating == .needsReview ? "arrow.clockwise" : "checkmark")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(rating == .needsReview ? StudyColor.error : StudyColor.accent)
            }
        }
        .studyCard()
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }
}

private struct VocabularyPracticeScreen: View {
    let returnLabel: String
    @Binding private var storedProgress: Data
    @Environment(\.dismiss) private var dismiss
    @State private var words: [VocabularyWord]
    @State private var answered = 0
    @State private var remembered = 0
    @State private var revealed = false

    init(words: [VocabularyWord], returnLabel: String, storedProgress: Binding<Data>) {
        // A review can change its own ordering, so keep its initial cards for this session.
        _words = State(initialValue: words)
        self.returnLabel = returnLabel
        _storedProgress = storedProgress
    }

    var body: some View {
        if answered < words.count {
            practice(word: words[answered])
                .navigationTitle("단어 암기 연습")
                .navigationBarTitleDisplayMode(.inline)
        } else {
            summary
                .navigationTitle("암기 연습 완료")
                .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func practice(word: VocabularyWord) -> some View {
        StudyScroll {
            VStack(alignment: .leading, spacing: 8) {
                ProgressView(value: Double(answered + 1), total: Double(words.count))
                    .accessibilityLabel("암기 연습 진행")
                Text("\(answered + 1) / \(words.count)")
                    .font(.headline.monospacedDigit())
                    .accessibilityIdentifier("vocabulary-session-position")
            }
            VStack(alignment: .leading, spacing: 16) {
                Text("히브리어 단어").font(.subheadline.bold()).foregroundStyle(StudyColor.accent)
                HebrewText(value: word.hebrew)
                    .accessibilityIdentifier("vocabulary-session-word")
                if revealed {
                    Divider()
                    Text(word.meaning)
                        .font(.title3.bold())
                        .accessibilityIdentifier("vocabulary-session-meaning")
                }
            }
            .studyCard(StudyColor.leaf)
            if revealed {
                Button("기억했어요") { advance(.remembered) }
                    .buttonStyle(RaisedAction())
                    .accessibilityIdentifier("vocabulary-known")
                Button("다시 볼게요") { advance(.needsReview) }
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("vocabulary-again")
            } else {
                Button("뜻 확인") { revealed = true }
                    .buttonStyle(RaisedAction())
                    .accessibilityIdentifier("vocabulary-reveal")
            }
        }
        .id(answered)
    }

    private func advance(_ rating: VocabularyRating) {
        guard revealed, words.indices.contains(answered) else { return }
        let progress = VocabularyProgress(storage: storedProgress)
        if let updated = progress.storageByRecording(rating, for: words[answered]) {
            storedProgress = updated
        }
        if rating == .remembered { remembered += 1 }
        revealed = false
        answered += 1
    }

    private var summary: some View {
        StudyScroll {
            VStack(alignment: .leading, spacing: 14) {
                Label("암기 연습을 마쳤습니다", systemImage: "checkmark.circle.fill")
                    .sectionTitle()
                    .foregroundStyle(StudyColor.accent)
                    .accessibilityIdentifier("vocabulary-session-complete")
                summaryCount("연습한 단어", count: answered, identifier: "vocabulary-summary-studied")
                summaryCount("기억한 단어", count: remembered, identifier: "vocabulary-summary-remembered")
                summaryCount("다시 볼 단어", count: answered - remembered, identifier: "vocabulary-summary-again")
            }
            .studyCard(StudyColor.leaf)

            Button(returnLabel) { dismiss() }
                .buttonStyle(RaisedAction())
                .accessibilityIdentifier("vocabulary-summary-done")
        }
    }

    private func summaryCount(_ label: String, count: Int, identifier: String) -> some View {
        LabeledContent(label) {
            Text("\(count)개")
                .font(.headline.monospacedDigit())
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label), \(count)개")
        .accessibilityIdentifier(identifier)
    }
}
