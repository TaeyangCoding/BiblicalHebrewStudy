import AVFoundation
import SwiftUI

struct VocabularyScreen: View {

    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage("vocabularyProgressV1") private var storedProgress = Data()
    @AppStorage("personalVocabularyV1") private var storedPersonalVocabulary = Data()
    @State private var filter = VocabularyFilter.all
    @State private var chapterFilter: Chapter.ID?
    @State private var showingPhotoImport = false
    @State private var wordBeingEdited: VocabularyWord?
    @State private var wordBeingDeleted: VocabularyWord?
    @State private var notice: String?
    @State private var personalReadFailed = false

    private var personalWords: [VocabularyWord] {
        (try? PersonalVocabulary(storage: storedPersonalVocabulary))?.words ?? []
    }

    private var allWords: [VocabularyWord] {
        VocabularyWord.starterWords + personalWords
    }

    private var basicWords: [VocabularyWord] {
        guard let chapterFilter else { return VocabularyWord.starterWords }
        return VocabularyWord.starterWords.filter { $0.chapter == chapterFilter }
    }

    private var words: [VocabularyWord] {
        switch filter {
        case .all: chapterFilter == nil ? allWords : basicWords
        case .basic: basicWords
        case .mine: personalWords
        }
    }

    private var scopeLabel: String {
        if let chapterFilter { return "\(chapterFilter)장 단어" }
        return filter == .all ? "전체 단어" : filter.label
    }

    private var reviewCount: Int? {
        (try? VocabularyProgress(storage: storedProgress))?.reviewWords(from: allWords).count
    }

    var body: some View {
        StudyScroll(spacing: 18) {
            studyActions

            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center) {
                    Text("학습 범위").sectionTitle()
                    Spacer(minLength: 8)
                    if filter != .mine { chapterMenu }
                }
                scopeFilters
            }

            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center) {
                    Text("단어 목록").sectionTitle()
                    Spacer(minLength: 8)
                    if filter != .basic {
                        Button {
                            notice = nil
                            showingPhotoImport = true
                        } label: {
                            Label("사진으로 내 단어 추가", systemImage: "camera")
                                .font(.caption.bold())
                                .foregroundStyle(StudyColor.accent)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .frame(minHeight: 44)
                                .background(StudyColor.leaf, in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .disabled(personalReadFailed)
                        .accessibilityIdentifier("vocabulary-photo-import")
                    }
                }
                if let notice {
                    Text(notice)
                        .font(.subheadline)
                        .foregroundStyle(StudyColor.accent)
                        .studyCard(StudyColor.leaf, border: StudyColor.accent.opacity(0.25), padding: 12)
                        .accessibilityIdentifier("vocabulary-personal-notice")
                }
                if filter != .basic, personalReadFailed {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("내 단어를 읽지 못했습니다.")
                            .sectionTitle()
                            .accessibilityIdentifier("vocabulary-personal-read-error")
                        Text("저장된 원본을 그대로 보관했습니다.")
                            .foregroundStyle(.secondary)
                        Button("다시 시도", action: checkPersonalStorage)
                            .buttonStyle(RaisedAction())
                            .accessibilityIdentifier("vocabulary-personal-retry")
                    }
                    .studyCard()
                }
                if filter != .mine || !personalReadFailed { wordList }
            }
        }
        .navigationTitle("단어")
        .onAppear(perform: checkPersonalStorage)
        .onChange(of: storedPersonalVocabulary) { _, _ in checkPersonalStorage() }
        .fullScreenCover(isPresented: $showingPhotoImport) {
            VocabularyPhotoScreen(onAdd: add)
        }
        .sheet(item: $wordBeingEdited) { word in
            PersonalWordEditor(word: word) { hebrew, meaning in
                var vocabulary = try PersonalVocabulary(storage: storedPersonalVocabulary)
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
        } message: { word in
            Text("‘\(word.hebrew)’ · \(word.displayedMeaning)\n\n이 항목의 암기·복습 기록도 함께 삭제됩니다.")
        }
    }

    private var scopeFilters: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
            : AnyLayout(HStackLayout(spacing: 4))
        return layout {
            ForEach(VocabularyFilter.allCases) { item in
                let isSelected = filter == item
                Button {
                    filter = item
                    if item == .mine { chapterFilter = nil }
                    notice = nil
                } label: {
                    Text(item.label)
                        .font(.subheadline.weight(isSelected ? .bold : .medium))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(isSelected ? StudyColor.accent : StudyColor.muted)
                        .background(
                            isSelected ? StudyColor.surface : Color.clear,
                            in: RoundedRectangle(cornerRadius: 10)
                        )
                        .shadow(color: isSelected ? Color.black.opacity(0.06) : .clear, radius: 2, y: 1)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("vocabulary-filter-\(item.rawValue)")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(4)
        .background(StudyColor.surfaceSecondary, in: RoundedRectangle(cornerRadius: 13))
        .overlay {
            RoundedRectangle(cornerRadius: 13)
                .strokeBorder(StudyColor.line, lineWidth: 1)
                .allowsHitTesting(false)
        }
    }

    private var wordList: some View {
        let personalWords = self.personalWords
        return LazyVStack(alignment: .leading, spacing: 10) {
            if filter != .mine {
                Text("기본 제공")
                    .font(.footnote.bold())
                    .foregroundStyle(StudyColor.muted)
                    .padding(.leading, 4)
                ForEach(basicWords) { word in
                    VocabularyRow(word: word, identifier: "vocabulary-row-\(word.id)")
                }
            }
            if filter != .basic && chapterFilter == nil {
                Text("내 단어")
                    .font(.footnote.bold())
                    .foregroundStyle(StudyColor.muted)
                    .padding(.top, filter == .all ? 8 : 0)
                    .padding(.leading, 4)
                if personalWords.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("아직 내 단어가 없습니다", systemImage: "bookmark")
                            .font(.headline)
                            .foregroundStyle(StudyColor.ink)
                            .accessibilityIdentifier("vocabulary-empty")
                        Text("사진에서 단어를 골라 내 단어 목록에 추가할 수 있습니다.")
                            .font(.subheadline)
                            .foregroundStyle(StudyColor.muted)
                    }
                    .studyCard(StudyColor.surface, padding: 16)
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

    private var chapterMenu: some View {
        Menu {
            Button("모든 장") { chapterFilter = nil }
            ForEach(Part.availableChapters) { chapter in
                Button(chapter.label) { chapterFilter = chapter.id }
                    .accessibilityIdentifier("word-chapter-\(chapter.id)")
            }
        } label: {
            Label(chapterFilter.map { "\($0)장 단어" } ?? "모든 장 단어", systemImage: "line.3.horizontal.decrease.circle")
                .font(.caption.bold())
                .foregroundStyle(StudyColor.accent)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(minHeight: 44)
                .background(StudyColor.surface, in: Capsule())
                .overlay {
                    Capsule().strokeBorder(StudyColor.line, lineWidth: 1)
                }
        }
        .accessibilityIdentifier("vocabulary-chapter-picker")
    }

    private func add(_ drafts: [VocabularyDraft]) {
        do {
            var vocabulary = try PersonalVocabulary(storage: storedPersonalVocabulary)
            let added = vocabulary.add(drafts)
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
            chapterFilter = nil
        } catch {
            notice = "단어를 저장하지 못했습니다. 다시 시도해 주세요."
        }
    }

    private func delete(_ word: VocabularyWord) {
        do {
            var vocabulary = try PersonalVocabulary(storage: storedPersonalVocabulary)
            vocabulary.remove(word.id)
            let progress = try VocabularyProgress(storage: storedProgress)
            guard let updatedProgress = progress.storageByRemoving(word.id) else {
                notice = "복습 기록을 저장하지 못했습니다. 다시 시도해 주세요."
                return
            }
            let updatedVocabulary = try vocabulary.encoded()
            storedPersonalVocabulary = updatedVocabulary
            storedProgress = updatedProgress
            notice = "‘\(word.hebrew)’ 항목을 삭제했습니다."
        } catch {
            notice = "단어를 삭제하지 못했습니다. 다시 시도해 주세요."
        }
    }

    private func checkPersonalStorage() {
        personalReadFailed = (try? PersonalVocabulary(storage: storedPersonalVocabulary)) == nil
    }

    private var studyActions: some View {
        let count = reviewCount
        let reviewDescription = count.map { $0 == 0 ? "연습한 단어가 여기에 모여요" : "학습한 단어 \($0)개" }
            ?? "복습 기록을 읽지 못했습니다."
        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                StudyCapsuleBadge(
                    text: "\(scopeLabel) · \(words.count)개",
                    foreground: StudyColor.accent,
                    background: StudyColor.leaf
                )
                .accessibilityIdentifier("vocabulary-scope")
                Spacer(minLength: 8)
            }

            NavigationLink {
                VocabularyPracticeScreen(
                    words: words,
                    returnLabel: "단어 목록으로",
                    storedProgress: $storedProgress
                )
            } label: {
                HStack {
                    Text("단어 카드 시작")
                    Spacer(minLength: 8)
                    Image(systemName: "arrow.right")
                        .font(.subheadline.weight(.semibold))
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, 16)
            }
            .buttonStyle(RaisedAction())
            .disabled(words.isEmpty)
            .accessibilityLabel("단어 카드 시작")
            .accessibilityIdentifier("vocabulary-practice")

            Divider().overlay(StudyColor.line)

            NavigationLink {
                VocabularyReviewScreen(
                    studyWords: allWords,
                    storedProgress: $storedProgress
                )
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "arrow.clockwise")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(StudyColor.accent)
                        .frame(width: 36, height: 36)
                        .background(StudyColor.leaf, in: RoundedRectangle(cornerRadius: 10))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("복습")
                            .font(.headline)
                            .foregroundStyle(StudyColor.ink)
                        Text(reviewDescription)
                            .font(.subheadline)
                            .foregroundStyle(StudyColor.muted)
                    }
                    Spacer()
                    if let count, count > 0 {
                        StudyCapsuleBadge(
                            text: "\(count)",
                            foreground: StudyColor.accent,
                            background: StudyColor.leaf
                        )
                        .accessibilityHidden(true)
                    }
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(StudyColor.muted)
                        .accessibilityHidden(true)
                }
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("vocabulary-review")
        }
        .studyCard(StudyColor.surface, padding: 16)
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
    @State private var loadedProgress: Result<VocabularyProgress, Error>?

    var body: some View {
        StudyScroll {
            switch loadedProgress {
            case .none:
                ProgressView("복습 기록을 읽는 중")
            case .success(let progress):
                reviewContent(progress)
            case .failure:
                VStack(alignment: .leading, spacing: 12) {
                    Label("복습 기록을 읽지 못했습니다.", systemImage: "exclamationmark.circle")
                        .sectionTitle()
                        .accessibilityIdentifier("vocabulary-review-error")
                    Text("기존 기록은 그대로 보관했습니다. 다시 읽어 보세요.")
                        .foregroundStyle(.secondary)
                    Button("다시 시도", action: reload)
                        .buttonStyle(RaisedAction())
                        .accessibilityIdentifier("vocabulary-review-retry")
                }
                .studyCard()
            }
        }
        .navigationTitle("단어 복습")
        .toolbar(.hidden, for: .tabBar)
        .onAppear(perform: reload)
        .onChange(of: storedProgress) { _, _ in
            if case .success = loadedProgress { reload() }
        }
    }

    private func reload() {
        loadedProgress = Result { try VocabularyProgress(storage: storedProgress) }
    }

    @ViewBuilder
    private func reviewContent(_ progress: VocabularyProgress) -> some View {
        let words = progress.reviewWords(from: studyWords)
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
}

private struct VocabularyRow: View {
    let word: VocabularyWord
    var rating: VocabularyRating? = nil
    let identifier: String
    var edit: (() -> Void)? = nil
    var delete: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .center, spacing: 10) {
                    if let chapter = word.chapter {
                        StudyCapsuleBadge(
                            text: "\(chapter)장",
                            foreground: StudyColor.accent,
                            background: StudyColor.leaf
                        )
                    }
                    if let rating {
                        Label(rating.label, systemImage: rating == .needsReview ? "arrow.clockwise" : "checkmark")
                            .font(.caption.bold())
                            .foregroundStyle(rating == .needsReview ? StudyColor.error : StudyColor.accent)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(
                                rating == .needsReview ? StudyColor.errorSurface : StudyColor.leaf,
                                in: Capsule()
                            )
                    }
                    Spacer(minLength: 6)
                    HebrewText(value: word.hebrew, compact: true, fillsWidth: false)
                        .foregroundStyle(StudyColor.ink)
                }
                StudyMixedText(value: word.displayedMeaning)
                    .font(.subheadline)
                    .foregroundStyle(word.meaning.isEmpty ? StudyColor.muted : StudyColor.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier(identifier)

            if let edit, let delete {
                Divider().overlay(StudyColor.line)
                HStack(spacing: 10) {
                    Button(action: edit) {
                        Label("수정", systemImage: "pencil")
                            .frame(minWidth: 68, minHeight: 36)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityLabel("\(word.hebrew) 수정")
                    .accessibilityIdentifier("vocabulary-mine-edit-\(word.id)")

                    Button(role: .destructive, action: delete) {
                        Label("삭제", systemImage: "trash")
                            .frame(minWidth: 68, minHeight: 36)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityLabel("\(word.hebrew) 삭제")
                    .accessibilityIdentifier("vocabulary-mine-delete-\(word.id)")
                }
                .font(.subheadline)
            }
        }
        .studyCard(StudyColor.surface, padding: 14)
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
                    StudyMixedText(value: word.displayedMeaning)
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
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.scenePhase) private var scenePhase
    @AccessibilityFocusState(for: .voiceOver) private var meaningFocused: Bool
    @State private var words: [VocabularyWord]
    @State private var answered = 0
    @State private var remembered = 0
    @State private var revealed = false
    @State private var speaker = AVSpeechSynthesizer()
    @State private var progressSaveFailed = false

    init(words: [VocabularyWord], returnLabel: String, storedProgress: Binding<Data>) {
        // A review can change its own ordering, so keep its initial cards for this session.
        _words = State(initialValue: words)
        self.returnLabel = returnLabel
        _storedProgress = storedProgress
    }

    var body: some View {
        Group {
            if answered < words.count {
                practice(word: words[answered])
                    .navigationTitle("단어 카드")
            } else {
                summary
                    .navigationTitle("암기 연습 완료")
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .onDisappear { speaker.stopSpeaking(at: .immediate) }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { speaker.stopSpeaking(at: .immediate) }
        }
        .alert("학습 기록을 저장하지 못했습니다.", isPresented: $progressSaveFailed) {
            Button("확인", role: .cancel) {}
        } message: {
            Text("기존 기록은 그대로 보관했습니다. 다시 시도해 주세요.")
        }
    }

    private func practice(word: VocabularyWord) -> some View {
        StudyScroll(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(revealed ? "뜻과 발음 확인" : "뜻을 먼저 떠올려 보세요")
                        .font(.subheadline)
                        .foregroundStyle(StudyColor.muted)
                    Spacer(minLength: 8)
                    Text("\(answered + 1) / \(words.count)")
                        .font(.caption.bold().monospacedDigit())
                        .foregroundStyle(StudyColor.accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(StudyColor.leaf, in: Capsule())
                        .accessibilityLabel("\(words.count)장 중 \(answered + 1)번째 카드")
                        .accessibilityIdentifier("vocabulary-session-position")
                }
                StudyProgressBar(value: Double(answered + 1), total: Double(words.count), height: 6)
            }
            VStack(alignment: .leading, spacing: 16) {
                HebrewText(value: word.hebrew, centered: true)
                    .foregroundStyle(StudyColor.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, revealed ? 12 : 34)
                    .accessibilityIdentifier("vocabulary-session-word")
                if revealed {
                    Divider().overlay(StudyColor.accent.opacity(0.22))
                    StudyMixedText(value: word.displayedMeaning, relativeTo: .title3)
                        .font(.title3.bold())
                        .foregroundStyle(StudyColor.ink)
                        .accessibilityFocused($meaningFocused)
                        .accessibilityIdentifier("vocabulary-session-meaning")
                        .onAppear { meaningFocused = true }
                    pronunciation(word)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 220, alignment: .leading)
            .studyCard(
                revealed ? StudyColor.leaf : StudyColor.surface,
                border: revealed ? StudyColor.accent.opacity(0.35) : StudyColor.line,
                radius: 20,
                padding: 22
            )
        }
        .id(answered)
        .sensoryFeedback(.selection, trigger: revealed)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 0) {
                Divider().overlay(StudyColor.line)
                cardActions
                    .frame(maxWidth: 640)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
            }
            .background(StudyColor.canvas)
        }
    }

    @ViewBuilder
    private var cardActions: some View {
        if revealed {
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: 8))
                : AnyLayout(HStackLayout(spacing: 10))
            layout {
                Button { advance(.needsReview) } label: {
                    Text("다시 볼게요")
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 34)
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("vocabulary-again")
                Button { advance(.remembered) } label: {
                    PrimaryActionLabel(title: "기억했어요")
                        .font(.headline)
                }
                .buttonStyle(.borderedProminent)
                .tint(StudyColor.button)
                .accessibilityIdentifier("vocabulary-known")
            }
            .controlSize(.large)
        } else {
            Button("답 보기") { revealed = true }
                .buttonStyle(RaisedAction())
                .accessibilityIdentifier("vocabulary-reveal")
        }
    }

    private func pronunciation(_ word: VocabularyWord) -> some View {
        let reading = VocabularyWord.studyPronunciations[word.id]
        let hangul = VocabularyWord.studyHangulPronunciations[word.id]
        let voice = AVSpeechSynthesisVoice(language: "he-IL")

        return VStack(alignment: .leading, spacing: 8) {
            if let hangul {
                Text("한글 읽기 \(hangul)")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(StudyColor.ink)
                    .accessibilityIdentifier("vocabulary-pronunciation-hangul")
            }
            if let reading {
                Text("로마자 읽기 \(reading)")
                    .font(.subheadline)
                    .foregroundStyle(StudyColor.muted)
                    .accessibilityIdentifier("vocabulary-pronunciation-reading")
            }
            if let voice {
                Button {
                    speaker.stopSpeaking(at: .immediate)
                    let utterance = AVSpeechUtterance(string: word.hebrew)
                    utterance.voice = voice
                    utterance.rate = 0.42
                    speaker.speak(utterance)
                } label: {
                    Label("현대 히브리어로 듣기", systemImage: "speaker.wave.2")
                        .font(.subheadline.weight(.semibold))
                        .frame(minHeight: 44)
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("vocabulary-pronunciation-audio")
            } else {
                Text("이 기기에는 히브리어 음성이 없습니다.")
                    .font(.footnote)
                    .foregroundStyle(StudyColor.muted)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(StudyColor.surface, in: RoundedRectangle(cornerRadius: 12))
    }

    private func advance(_ rating: VocabularyRating) {
        guard revealed, words.indices.contains(answered) else { return }
        guard let progress = try? VocabularyProgress(storage: storedProgress),
              let updated = progress.storageByRecording(rating, for: words[answered]) else {
            progressSaveFailed = true
            return
        }
        storedProgress = updated
        if rating == .remembered { remembered += 1 }
        revealed = false
        meaningFocused = false
        speaker.stopSpeaking(at: .immediate)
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
