import SwiftUI

struct VocabularyScreen: View {
    @AppStorage("vocabularyProgressV1") private var storedProgress = Data()
    @AppStorage("personalVocabularyV1") private var storedPersonalVocabulary = Data()
    @State private var filter = VocabularyFilter.all
    @State private var showingPhotoImport = false
    @State private var wordBeingEdited: VocabularyWord?
    @State private var wordBeingDeleted: VocabularyWord?
    @State private var notice: String?

    private var personalVocabulary: PersonalVocabulary {
        PersonalVocabulary(storage: storedPersonalVocabulary)
    }

    private var words: [VocabularyWord] {
        switch filter {
        case .all: VocabularyWord.starterWords + personalVocabulary.words
        case .basic: VocabularyWord.starterWords
        case .mine: personalVocabulary.words
        }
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
                            notice = nil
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

            if filter != .basic {
                Button {
                    notice = nil
                    showingPhotoImport = true
                } label: {
                    Label("사진으로 단어 추가", systemImage: "camera")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("vocabulary-photo-import")
            }
            if let notice {
                Text(notice)
                    .font(.subheadline)
                    .accessibilityIdentifier("vocabulary-personal-notice")
            }

            wordList
        }
        .navigationTitle("단어")
        .fullScreenCover(isPresented: $showingPhotoImport) {
            VocabularyPhotoScreen(onAdd: add)
        }
        .sheet(item: $wordBeingEdited) { word in
            PersonalWordEditor(word: word) { hebrew, meaning in
                var vocabulary = personalVocabulary
                try vocabulary.update(word.id, hebrew: hebrew, meaning: meaning)
                storedPersonalVocabulary = try vocabulary.encoded()
            }
        }
        .alert(
            "이 단어를 삭제하시겠습니까?",
            isPresented: Binding(
                get: { wordBeingDeleted != nil },
                set: { if !$0 { wordBeingDeleted = nil } }
            ),
            presenting: wordBeingDeleted
        ) { word in
            Button("취소", role: .cancel) {}
            Button("삭제", role: .destructive) { delete(word) }
                .accessibilityIdentifier("vocabulary-delete-confirm")
        } message: { _ in
            Text("내 단어 목록과 이 단어의 암기·복습 기록에서 삭제됩니다.")
        }
    }

    private var wordList: some View {
        let personalWords = personalVocabulary.words
        return LazyVStack(alignment: .leading, spacing: 12) {
            if filter != .mine {
                Text("기본 제공 단어").sectionTitle()
                ForEach(VocabularyWord.starterWords) { word in
                    VocabularyRow(word: word, identifier: "vocabulary-row-\(word.id)")
                }
            }
            if filter != .basic {
                Text("내 단어").sectionTitle()
                if personalWords.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("아직 내 단어가 없습니다", systemImage: "bookmark")
                            .font(.headline)
                            .accessibilityIdentifier("vocabulary-empty")
                        Text("사진에서 단어를 골라 내 단어 목록에 추가할 수 있습니다.")
                            .foregroundStyle(.secondary)
                    }
                    .studyCard()
                }
                ForEach(personalWords) { word in
                    VocabularyRow(
                        word: word,
                        identifier: "vocabulary-row-\(word.id)",
                        edit: { wordBeingEdited = word },
                        delete: { wordBeingDeleted = word }
                    )
                }
            }
        }
    }

    private func add(_ drafts: [VocabularyDraft]) {
        var vocabulary = personalVocabulary
        let added = vocabulary.add(drafts)
        do {
            if added > 0 {
                storedPersonalVocabulary = try vocabulary.encoded()
                let skipped = drafts.count - added
                notice = skipped > 0
                    ? "\(added)개를 추가했습니다. \(skipped)개는 이미 있거나 표기를 확인해야 합니다."
                    : "\(added)개를 내 단어에 추가했습니다."
            } else {
                notice = "추가할 새 단어가 없습니다. 표기와 기존 목록을 확인해 주세요."
            }
            filter = .mine
        } catch {
            notice = "단어를 저장하지 못했습니다. 다시 시도해 주세요."
        }
    }

    private func delete(_ word: VocabularyWord) {
        var vocabulary = personalVocabulary
        vocabulary.remove(word.id)
        do {
            storedPersonalVocabulary = try vocabulary.encoded()
            if let progress = VocabularyProgress(storage: storedProgress).storageByRemoving(word.id) {
                storedProgress = progress
            }
            notice = nil
        } catch {
            notice = "단어를 삭제하지 못했습니다. 다시 시도해 주세요."
        }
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
            VocabularyReviewScreen(studyWords: words, storedProgress: $storedProgress)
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
    let studyWords: [VocabularyWord]
    @Binding var storedProgress: Data

    var body: some View {
        let progress = VocabularyProgress(storage: storedProgress)
        let words = progress.reviewWords(from: studyWords)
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

            if !studyWords.isEmpty {
                NavigationLink(words.isEmpty ? "단어 암기 연습 시작" : "복습 시작") {
                    VocabularyPracticeScreen(
                        words: words.isEmpty ? studyWords : words,
                        returnLabel: "복습 목록으로",
                        storedProgress: $storedProgress
                    )
                }
                .buttonStyle(RaisedAction())
                .accessibilityIdentifier("vocabulary-review-start")
            }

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
    var edit: (() -> Void)? = nil
    var delete: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    if let chapter = word.chapter {
                        Text("\(chapter)장")
                            .font(.caption.bold())
                            .foregroundStyle(StudyColor.accent)
                    }
                    HebrewText(value: word.hebrew, compact: true)
                }
                Text(word.displayedMeaning)
                    .foregroundStyle(word.meaning.isEmpty ? Color.secondary : StudyColor.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let rating {
                    Label(rating.label, systemImage: rating == .needsReview ? "arrow.clockwise" : "checkmark")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(rating == .needsReview ? StudyColor.error : StudyColor.accent)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier(identifier)

            if let edit, let delete {
                HStack(spacing: 12) {
                    Button(action: edit) {
                        Label("수정", systemImage: "pencil")
                            .frame(minWidth: 64, minHeight: 36)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityLabel("\(word.hebrew) 수정")
                    .accessibilityIdentifier("vocabulary-mine-edit-\(word.id)")

                    Button(role: .destructive, action: delete) {
                        Label("삭제", systemImage: "trash")
                            .frame(minWidth: 64, minHeight: 36)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityLabel("\(word.hebrew) 삭제")
                    .accessibilityIdentifier("vocabulary-mine-delete-\(word.id)")
                }
                .font(.subheadline)
            }
        }
        .studyCard()
    }
}

private struct PersonalWordEditor: View {
    let word: VocabularyWord
    let onSave: (String, String) throws -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var hebrew: String
    @State private var meaning: String
    @State private var error: String?

    init(word: VocabularyWord, onSave: @escaping (String, String) throws -> Void) {
        self.word = word
        self.onSave = onSave
        _hebrew = State(initialValue: word.hebrew)
        _meaning = State(initialValue: word.meaning)
    }

    var body: some View {
        NavigationStack {
            StudyScroll {
                VStack(alignment: .leading, spacing: 8) {
                    Text("수정 전 단어").font(.subheadline.bold()).foregroundStyle(StudyColor.accent)
                    HebrewText(value: word.hebrew)
                    Text(word.displayedMeaning)
                }
                .studyCard(StudyColor.leaf)

                VStack(alignment: .leading, spacing: 8) {
                    Text("히브리어 표기").font(.headline)
                    TextField("히브리어 표기", text: $hebrew)
                        .textFieldStyle(.roundedBorder)
                        .font(StudyTypography.hebrewFont.map { .custom($0, size: 26, relativeTo: .title3) } ?? .title3)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .environment(\.layoutDirection, .rightToLeft)
                        .accessibilityIdentifier("vocabulary-edit-hebrew")

                    Text("학습용 뜻 (선택)").font(.headline)
                    TextField("학습용 뜻", text: $meaning)
                        .textFieldStyle(.roundedBorder)
                        .accessibilityIdentifier("vocabulary-edit-meaning")
                }

                if let error {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(StudyColor.error)
                        .accessibilityIdentifier("vocabulary-edit-error")
                }

                Button("저장", action: save)
                    .buttonStyle(RaisedAction())
                    .disabled(!PersonalVocabulary.isValidHebrew(hebrew))
                    .accessibilityIdentifier("vocabulary-edit-save")
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("단어 수정")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") { dismiss() }
                }
            }
        }
    }

    private func save() {
        do {
            try onSave(hebrew, meaning)
            dismiss()
        } catch let issue as PersonalVocabulary.EditError {
            error = issue.localizedDescription
        } catch {
            self.error = "단어를 저장하지 못했습니다. 다시 시도해 주세요."
        }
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
                    Text(word.displayedMeaning)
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
