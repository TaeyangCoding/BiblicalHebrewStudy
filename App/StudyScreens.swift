import AVFoundation
import SwiftUI
import UIKit

struct HomeScreen: View {
    let latestAttempts: [Chapter.ID: Attempt]
    let showCatalog: () -> Void

    private var nextChapter: Chapter? {
        Part.availableChapters.first { latestAttempts[$0.id] == nil }
    }

    private var completedCount: Int {
        Part.availableChapters.count { latestAttempts[$0.id] != nil }
    }

    var body: some View {
        let total = Part.availableChapters.count
        StudyScroll(spacing: 14) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("성서 히브리어")
                        .font(.largeTitle.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text("글자부터 성경 읽기까지, 한 장씩 익혀 보세요.")
                        .font(.subheadline)
                        .foregroundStyle(StudyColor.muted)
                }
                Spacer(minLength: 4)
                StudyCapsuleBadge(
                    text: "\(completedCount)/\(total)장",
                    foreground: StudyColor.accent,
                    background: StudyColor.leaf
                )
                .accessibilityHidden(true)
            }
            .foregroundStyle(StudyColor.ink)

            HomeVerse()
            learningPanel
            NavigationLink(value: StudyRoute.history) {
                Label("학습 기록", systemImage: "clock.arrow.circlepath")
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            .studyCard()
            .accessibilityIdentifier("grammar-history")
            supportCard
                .padding(.bottom, 8)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var learningPanel: some View {
        let total = Part.availableChapters.count
        return VStack(alignment: .leading, spacing: 16) {
            if let nextChapter {
                VStack(alignment: .leading, spacing: 6) {
                    Text(completedCount == 0 ? "첫 번째 학습 · \(nextChapter.id)장" : "다음 학습 · \(nextChapter.id)장")
                        .font(.caption.bold().monospacedDigit())
                        .foregroundStyle(Color.white.opacity(0.88))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.16), in: Capsule())
                    Text(nextChapter.title)
                        .font(.title2.bold())
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(nextChapter.label)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("home-next-lesson")
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text("전체 과정 완료")
                        .font(.caption.bold())
                        .foregroundStyle(Color.white.opacity(0.85))
                    Text("학습 가능한 문법을 모두 마쳤어요")
                        .font(.title2.bold())
                }
                .accessibilityIdentifier("home-lessons-completed")
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    Text("\(total)장 중 \(completedCount)장 완료")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(Color.white.opacity(0.92))
                    Spacer(minLength: 8)
                    Text("\(Int((Double(completedCount) / Double(max(total, 1))) * 100))%")
                        .font(.caption.bold().monospacedDigit())
                        .foregroundStyle(Color.white.opacity(0.82))
                        .accessibilityHidden(true)
                }
                StudyProgressBar(
                    value: Double(completedCount),
                    total: Double(total),
                    fill: .white,
                    track: Color.white.opacity(0.24),
                    height: 8
                )
            }

            if let nextChapter {
                NavigationLink(value: StudyRoute.chapter(nextChapter.id)) {
                    panelAction(completedCount == 0 ? "학습 시작" : "이어서 학습")
                }
                .buttonStyle(.plain)
                .accessibilityLabel(completedCount == 0 ? "학습 시작" : "이어서 학습")
                .accessibilityHint(nextChapter.label)
                .accessibilityIdentifier("home-start-lesson")
            } else {
                Button(action: showCatalog) { panelAction("문법 다시 보기") }
                    .buttonStyle(.plain)
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [StudyColor.button, StudyColor.buttonLip],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 22)
        )
        .shadow(color: StudyColor.buttonLip.opacity(0.22), radius: 8, y: 4)
    }

    private func panelAction(_ title: String) -> some View {
        HStack {
            Text(title).font(.headline)
            Spacer(minLength: 8)
            Image(systemName: "arrow.right")
                .font(.subheadline.weight(.semibold))
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(minHeight: 50)
        .foregroundStyle(StudyColor.button)
        .background(.white, in: RoundedRectangle(cornerRadius: 13))
        .contentShape(Rectangle())
    }

    private var supportCard: some View {
        NavigationLink(value: StudyRoute.support) {
            HStack(spacing: 12) {
                Image(systemName: "info.circle")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(StudyColor.muted)
                    .frame(width: 34, height: 34)
                    .background(StudyColor.surfaceSecondary, in: RoundedRectangle(cornerRadius: 9))
                    .accessibilityHidden(true)
                Text("출처 및 개인정보")
                    .font(.subheadline)
                    .foregroundStyle(StudyColor.ink)
                Spacer(minLength: 6)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(StudyColor.muted)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("study-support")
        .background(StudyColor.surface, in: RoundedRectangle(cornerRadius: StudyMetrics.cardRadius))
        .overlay {
            RoundedRectangle(cornerRadius: StudyMetrics.cardRadius)
                .strokeBorder(StudyColor.line, lineWidth: 1)
                .allowsHitTesting(false)
        }
        .shadow(color: Color.black.opacity(0.03), radius: 3, y: 1)
    }
}

struct GrammarHistoryScreen: View {
    @Binding var storedAttempts: Data
    @State private var history: Result<[Attempt], Error>?

    var body: some View {
        StudyScroll {
            switch history {
            case .none:
                ProgressView("학습 기록을 읽는 중")
            case .failure:
                VStack(alignment: .leading, spacing: 12) {
                    Text("학습 기록을 읽지 못했습니다.")
                        .sectionTitle()
                        .accessibilityIdentifier("grammar-history-error")
                    Button("다시 시도", action: reload)
                        .buttonStyle(RaisedAction())
                        .accessibilityIdentifier("grammar-history-retry")
                }
                .studyCard()
            case .success(let attempts):
                if attempts.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("아직 학습 기록이 없습니다.")
                            .sectionTitle()
                            .accessibilityIdentifier("grammar-history-empty")
                        if let first = Part.availableChapters.first {
                            NavigationLink("첫 주제 학습하기", value: StudyRoute.chapter(first.id))
                                .buttonStyle(RaisedAction())
                        }
                    }
                    .studyCard()
                }
                ForEach(attempts) { attempt in
                    if let chapter = Part.chapters.first(where: { $0.id == attempt.chapter }) {
                        NavigationLink(value: StudyRoute.results(attempt)) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(chapter.label).font(.headline)
                                Text(attempt.date, format: .dateTime.year().month().day().hour().minute())
                                Text("정답 \(attempt.score) / \(attempt.questions.count)")
                            }
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        }
                        .studyCard()
                        .accessibilityIdentifier("grammar-history-result")
                    }
                }
            }
        }
        .navigationTitle("학습 기록")
        .onAppear(perform: reload)
    }

    private func reload() {
        history = Result { try Attempt.history(from: storedAttempts) }
    }
}

private struct HomeVerse: View {
    private let verse = Lesson.Example.openingVerse
    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 8) {
                StudyCapsuleBadge(
                    text: "첫 구절 읽기",
                    foreground: StudyColor.warmAccent,
                    background: StudyColor.warmTint
                )
                Spacer(minLength: 8)
                if copied {
                    Label("복사됨", systemImage: "checkmark")
                        .font(.caption.bold())
                        .foregroundStyle(StudyColor.accent)
                        .accessibilityIdentifier("home-verse-copied")
                } else {
                    Text("두 번 탭해 복사")
                        .font(.caption)
                        .foregroundStyle(StudyColor.muted)
                        .accessibilityHidden(true)
                }
            }

            HebrewText(value: verse.hebrew, centered: false)
                .foregroundStyle(StudyColor.ink)
                .padding(.vertical, 4)
                .modifier(HebrewCopyGesture(value: verse.hebrew, copied: $copied))
                .accessibilityIdentifier("verse")

            Divider()
                .overlay(StudyColor.line)

            VStack(alignment: .leading, spacing: 6) {
                Text(verse.meaning)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(StudyColor.ink)
                if let source = verse.source {
                    Link(destination: source) {
                        HStack(spacing: 4) {
                            Text(verse.reference)
                            Image(systemName: "arrow.up.right")
                                .font(.caption2.weight(.semibold))
                                .accessibilityHidden(true)
                        }
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(StudyColor.accent)
                    }
                    .accessibilityLabel(verse.reference)
                    .accessibilityHint("Sefaria에서 본문 열기")
                }
            }
        }
        .studyCard(StudyColor.surface, padding: 18)
    }
}

private struct HebrewCopyGesture: ViewModifier {
    let value: String
    @Binding var copied: Bool
    @State private var receipt: UUID?

    func body(content: Content) -> some View {
        content
            .contentShape(Rectangle())
            .onTapGesture(count: 2, perform: copy)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint("두 번 탭하면 히브리어를 복사합니다.")
            .accessibilityAction { copy() }
            .accessibilityAction(named: Text("히브리어 복사"), copy)
            .task(id: receipt) {
                guard receipt != nil else { return }
                try? await Task.sleep(for: .seconds(2))
                guard !Task.isCancelled else { return }
                copied = false
            }
    }

    private func copy() {
        UIPasteboard.general.string = value
        copied = true
        receipt = UUID()
        AccessibilityNotification.Announcement("히브리어를 복사했습니다").post()
    }
}

struct CatalogScreen: View {
    let latestAttempts: [Chapter.ID: Attempt]

    private func progress(for chapterID: Chapter.ID) -> Int {
        guard let attempt = latestAttempts[chapterID], !attempt.questions.isEmpty else { return 0 }
        let total = attempt.questions.count
        let answered = min(attempt.answers.count, total)
        return Int(Double(answered) / Double(total) * 100)
    }

    private var completedCount: Int {
        Part.availableChapters.count { latestAttempts[$0.id] != nil }
    }

    var body: some View {
        let total = Part.availableChapters.count
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("전체 학습 현황")
                            .font(.subheadline.bold())
                            .foregroundStyle(StudyColor.ink)
                        Spacer(minLength: 8)
                        Text("\(completedCount) / \(total)장 완료")
                            .font(.caption.bold().monospacedDigit())
                            .foregroundStyle(StudyColor.accent)
                    }
                    StudyProgressBar(value: Double(completedCount), total: Double(total), height: 8)
                }
                .studyCard(StudyColor.surface, padding: 15)
                .padding(.top, 4)

                ForEach(Part.all) { part in
                    HStack(spacing: 8) {
                        StudyCapsuleBadge(
                            text: "제\(part.id)부",
                            foreground: StudyColor.accent,
                            background: StudyColor.leaf
                        )
                        Text(part.title)
                            .font(.headline.bold())
                            .foregroundStyle(StudyColor.ink)
                    }
                    .padding(.top, 14)
                    .padding(.bottom, 2)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(part.label)
                    .accessibilityAddTraits(.isHeader)

                    ForEach(part.chapters) { chapter in
                        let pct = progress(for: chapter.id)
                        let available = chapter.lesson != nil
                        let completed = available && pct == 100
                        let status = available ? "진도율 \(pct)%" : "준비 중"
                        NavigationLink(value: StudyRoute.chapter(chapter.id)) {
                            HStack(spacing: 13) {
                                Group {
                                    if completed {
                                        Image(systemName: "checkmark")
                                            .font(.subheadline.bold())
                                            .foregroundStyle(.white)
                                            .frame(width: 38, height: 38)
                                            .background(StudyColor.button, in: RoundedRectangle(cornerRadius: 11))
                                    } else {
                                        Text(String(chapter.id))
                                            .font(.subheadline.bold().monospacedDigit())
                                            .frame(width: 38, height: 38)
                                            .foregroundStyle(available ? StudyColor.accent : StudyColor.muted)
                                            .background(
                                                available ? StudyColor.leaf : StudyColor.surfaceSecondary,
                                                in: RoundedRectangle(cornerRadius: 11)
                                            )
                                    }
                                }
                                .accessibilityHidden(true)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(chapter.title)
                                        .font(.headline)
                                        .foregroundStyle(available ? StudyColor.ink : StudyColor.muted)
                                    HStack(spacing: 6) {
                                        Text(status)
                                            .font(.caption.weight(.medium).monospacedDigit())
                                            .foregroundStyle(available ? StudyColor.accent : StudyColor.muted)
                                        if available && pct > 0 && pct < 100 {
                                            StudyProgressBar(value: Double(pct), total: 100, height: 4)
                                                .frame(width: 48)
                                        }
                                    }
                                }
                                Spacer(minLength: 6)
                                Image(systemName: available ? "chevron.right" : "clock")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(StudyColor.muted)
                                    .accessibilityHidden(true)
                            }
                            .studyCard(
                                available ? StudyColor.surface : StudyColor.surface.opacity(0.65),
                                border: completed ? StudyColor.accent.opacity(0.35) : StudyColor.line,
                                padding: 14
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("chapter-\(chapter.id)")
                        .accessibilityLabel(chapter.label)
                        .accessibilityValue(status)
                    }
                }
            }
            .frame(maxWidth: 640)
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity)
        }
        .background(StudyColor.canvas.ignoresSafeArea())
        .navigationTitle("문법 주제")
    }
}

struct ChapterScreen: View {
    let chapter: Chapter
    let part: Part?
    let showCatalog: () -> Void

    private var isAlphabet: Bool { chapter.id == 1 }

    var body: some View {
        StudyScroll(spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                if let part {
                    StudyCapsuleBadge(
                        text: "제\(part.id)부 · \(chapter.id)장",
                        foreground: StudyColor.accent,
                        background: StudyColor.leaf
                    )
                }
                Text(chapter.title)
                    .font(.largeTitle.bold())
                    .foregroundStyle(StudyColor.ink)
                    .accessibilityAddTraits(.isHeader)
            }

            if chapter.lesson != nil {
                VStack(alignment: .leading, spacing: 10) {
                    Text("개념 학습")
                        .font(.footnote.bold())
                        .foregroundStyle(StudyColor.muted)
                        .padding(.leading, 4)

                    StudyRouteCard("문법 설명", description: "핵심 규칙과 예시 보기",
                                   icon: "book", route: .chapterGrammar(chapter.id), id: "chapter-grammar")
                    if isAlphabet {
                        AlphabetLesson()
                    } else {
                        if chapter.id == 4 {
                            StudyRouteCard("불규칙 명사 정리", description: "성·수와 끝모양이 달라지는 예 비교",
                                           icon: "text.book.closed", route: .irregularNouns, id: "noun-irregular-link")
                        }
                        if chapter.id != 2 {
                            StudyRouteCard("\(chapter.id)장 학습", description: "성경 예문과 형태 분석 보기",
                                           icon: "book.pages", route: .chapterLearning(chapter.id), id: "chapter-learning")
                        }
                        Text("연습문제")
                            .sectionTitle()
                            .padding(.top, 10)
                        if chapter.id == 2 {
                            VowelLesson()
                        } else if chapter.id == 4 {
                            ForEach(NounQuizMode.allCases, id: \.self) { mode in
                                StudyRouteCard(mode.title, description: "10문제 · \(mode.description)",
                                               icon: "checkmark.circle", route: .nounQuiz(mode),
                                               id: "noun-quiz-\(mode.rawValue)")
                            }
                        } else {
                            StudyRouteCard("연습 문제 풀기", description: "이 장에서 배운 내용 확인하기",
                                           icon: "checkmark.circle", route: .practice(chapter.id), id: "start-practice",
                                           recommended: true)
                        }
                    }
                }

                if isAlphabet {
                    NavigationLink(value: StudyRoute.support) {
                        HStack {
                            Label("학습 자료와 출처", systemImage: "info.circle")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(StudyColor.muted)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(StudyColor.muted)
                                .accessibilityHidden(true)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .frame(minHeight: 44)
                        .background(StudyColor.surface, in: RoundedRectangle(cornerRadius: 12))
                        .overlay {
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(StudyColor.line, lineWidth: 1)
                                .allowsHitTesting(false)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("study-chapter-sources")
                }
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    Label("준비 중인 주제입니다", systemImage: "book.closed")
                        .sectionTitle()
                        .accessibilityIdentifier("unavailable-title")
                    Text("지금 학습할 수 있는 장은 \(Part.availableChapters.count)개입니다.")
                        .foregroundStyle(StudyColor.muted)
                    Button("문법 주제 목록으로", action: showCatalog)
                        .buttonStyle(RaisedAction())
                        .accessibilityIdentifier("unavailable-back-to-catalog")
                }
                .studyCard()
            }
        }
        .navigationTitle("\(chapter.id)장")
        .navigationBarTitleDisplayMode(.inline)
    }

}

private struct AlphabetLesson: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            StudyRouteCard("알파벳 학습", description: "글자 22개와 이름, 문미형 살펴보기",
                         icon: "character.book.closed", route: .alphabetLearning, id: "alphabet-learning-link")

            Text("연습문제")
                .sectionTitle()
                .padding(.top, 10)

            StudyRouteCard("이름 맞히기", description: "글자를 보고 이름 고르기",
                         icon: "textformat", route: .alphabetQuiz(.name, .all),
                         id: "alphabet-quiz-name", recommended: true)

            StudyRouteCard("모양 맞히기", description: "이름을 보고 글자 고르기",
                         icon: "character", route: .alphabetQuiz(.shape, .all), id: "alphabet-quiz-shape")
            StudyRouteCard("손가락으로 쓰기", description: "손으로 따라 쓰며 익히기",
                         icon: "hand.draw", route: .alphabetWriting(.all), id: "alphabet-writing")
            StudyRouteCard("이름 말해 보기", description: "먼저 말하고 정답 확인",
                         icon: "text.bubble", route: .alphabetRecall(.all), id: "alphabet-recall")
            StudyRouteCard("문미형 연습", description: "단어 끝에서 달라지는 글자 익히기",
                         icon: "text.alignright", route: .practice(1), id: "start-practice")
        }
    }
}

private struct StudyRouteCard: View {
    let title: String
    let description: String
    let icon: String
    let route: StudyRoute
    let id: String
    let recommended: Bool

    init(_ title: String, description: String, icon: String, route: StudyRoute,
         id: String, recommended: Bool = false) {
        self.title = title
        self.description = description
        self.icon = icon
        self.route = route
        self.id = id
        self.recommended = recommended
    }

    var body: some View {
        NavigationLink(value: route) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(recommended ? Color.white : StudyColor.accent)
                    .frame(width: 40, height: 40)
                    .background(
                        recommended ? Color.white.opacity(0.18) : StudyColor.leaf,
                        in: RoundedRectangle(cornerRadius: 11)
                    )
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    if recommended {
                        Text("추천 연습")
                            .font(.caption.bold())
                            .foregroundStyle(Color.white.opacity(0.86))
                    }
                    Text(title)
                        .font(recommended ? .title3.bold() : .headline)
                        .foregroundStyle(recommended ? Color.white : StudyColor.ink)
                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(recommended ? Color.white.opacity(0.90) : StudyColor.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                Image(systemName: recommended ? "arrow.right" : "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(recommended ? Color.white : StudyColor.muted)
                    .accessibilityHidden(true)
            }
            .padding(15)
            .frame(maxWidth: .infinity, minHeight: 68, alignment: .leading)
            .background {
                if recommended {
                    LinearGradient(
                        colors: [StudyColor.button, StudyColor.buttonLip],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .clipShape(RoundedRectangle(cornerRadius: StudyMetrics.cardRadius))
                } else {
                    RoundedRectangle(cornerRadius: StudyMetrics.cardRadius)
                        .fill(StudyColor.surface)
                }
            }
            .overlay {
                if !recommended {
                    RoundedRectangle(cornerRadius: StudyMetrics.cardRadius)
                        .strokeBorder(StudyColor.line, lineWidth: 1)
                        .allowsHitTesting(false)
                }
            }
            .shadow(color: Color.black.opacity(recommended ? 0.10 : 0.03), radius: recommended ? 6 : 3, y: recommended ? 3 : 1)
            .contentShape(RoundedRectangle(cornerRadius: StudyMetrics.cardRadius))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityHint(description)
        .accessibilityIdentifier(id)
    }
}

struct AlphabetLearningScreen: View {
    var body: some View {
        StudyScroll(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("기본 22자와 문미형")
                    .font(.headline)
                    .foregroundStyle(StudyColor.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("알레프부터 타브까지 기본 글자는 22자입니다. 신과 쉰은 점의 위치로 구별합니다. 다섯 글자는 단어 끝에서 문미형으로 바뀝니다.")
                    .font(.subheadline)
                    .foregroundStyle(StudyColor.muted)
            }
            .studyCard(StudyColor.leaf, border: StudyColor.accent.opacity(0.22), padding: 15)

            VStack(spacing: 10) {
                ForEach(Array(HebrewLetter.all.enumerated()), id: \.element.id) { index, letter in
                    VStack(spacing: 10) {
                        ForEach(Array(letter.practiceForms.enumerated()), id: \.element.id) { formIndex, form in
                            if formIndex > 0 {
                                Divider().overlay(StudyColor.line)
                            }
                            HStack(spacing: 12) {
                                if formIndex == 0 {
                                    Text(String(format: "%02d", index + 1))
                                        .font(.caption.bold().monospacedDigit())
                                        .foregroundStyle(StudyColor.accent)
                                        .frame(width: 28, height: 28)
                                        .background(StudyColor.leaf, in: RoundedRectangle(cornerRadius: 8))
                                        .accessibilityHidden(true)
                                } else {
                                    Color.clear.frame(width: 28, height: 28).accessibilityHidden(true)
                                }
                                Text(form.name)
                                    .font(.headline)
                                    .foregroundStyle(StudyColor.ink)
                                Spacer(minLength: 4)
                                if let final = form.final {
                                    VStack(spacing: 2) {
                                        Text("문미형")
                                            .font(.caption)
                                            .foregroundStyle(StudyColor.muted)
                                        glyphChip(final, surface: StudyColor.surfaceSecondary)
                                    }
                                }
                                glyphChip(form.glyph, surface: StudyColor.leaf)
                            }
                        }
                    }
                    .studyCard(StudyColor.surface, padding: 14)
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("alphabet-learning-letter-\(index + 1)")
                }
            }

            if let source = URL(string: "https://drbarrick.org/wp-content/uploads/2017/01/B_B_Hebrew_Grammar_2012.pdf") {
                Link("알파벳과 문미형 출처 · Barrick & Busenitz", destination: source)
                    .font(.footnote)
            }
        }
        .navigationTitle("알파벳 학습")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func glyphChip(_ text: String, surface: Color) -> some View {
        HebrewText(value: text, compact: true, centered: true, fillsWidth: false)
            .foregroundStyle(StudyColor.ink)
            .frame(minWidth: 48, minHeight: 44)
            .padding(.horizontal, 6)
            .background(surface, in: RoundedRectangle(cornerRadius: 11))
    }
}

private struct VowelLesson: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            StudyRouteCard("단어 발음 고르기 · \(WordPronunciationQuiz.count)문제",
                           description: "단어 카드와 같은 한글 근사 발음으로 읽기",
                           icon: "text.bubble", route: .vowelQuiz(.wordPronunciation),
                           id: "start-practice", recommended: true)
            StudyRouteCard("모음 카드", description: "모양을 보고 이름과 소리, 분류 떠올리기",
                           icon: "rectangle.on.rectangle", route: .vowelRecall, id: "vowel-recall")
            ForEach([VowelQuizMode.name, .category], id: \.self) { mode in
                StudyRouteCard(mode.title, description: mode.prompt, icon: "questionmark.circle",
                               route: .vowelQuiz(mode), id: "vowel-quiz-\(mode.rawValue)")
            }
            StudyRouteCard("모음점 써 보기", description: "모음 부호의 위치와 모양 익히기",
                           icon: "hand.draw", route: .vowelWriting, id: "vowel-writing")
        }
    }
}

struct ChapterGrammarScreen: View {
    let chapter: Chapter
    let lesson: Lesson

    var body: some View {
        let guide = GrammarGuide.byChapter[chapter.id]
        let recap = GrammarGuide.recaps[chapter.id]
        StudyScroll(spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                StudyCapsuleBadge(
                    text: "\(chapter.id)장 문법",
                    foreground: StudyColor.accent,
                    background: StudyColor.leaf
                )
                Text(chapter.title)
                    .font(.largeTitle.bold())
                    .foregroundStyle(StudyColor.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("grammar-detail-title")
            }

            if chapter.id == 2 {
                vowelIntroduction
                VowelReference()
                LessonExamples(examples: lesson.examples, showsPronunciation: true, copyStyle: .none)
            } else if let guide {
                Text(guide.intro)
                    .font(.body)
                    .foregroundStyle(StudyColor.ink)
                    .studyCard(StudyColor.surface, padding: 16)
                if chapter.id == 4 {
                    NounEndingTable()
                }
                if let comparison = GrammarGuide.comparisons[chapter.id] {
                    GrammarComparisonTable(comparison: comparison)
                }
                ForEach(guide.sections, id: \.title) { section in
                    VStack(alignment: .leading, spacing: 12) {
                        Text(section.title).sectionTitle()
                        StudyMixedText(value: section.body)
                            .foregroundStyle(StudyColor.ink)
                        if !section.examples.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                ForEach(Array(section.examples.enumerated()), id: \.element.hebrew) { idx, example in
                                    if idx > 0 {
                                        Divider().overlay(StudyColor.line)
                                    }
                                    VStack(alignment: .leading, spacing: 4) {
                                        HebrewText(value: example.hebrew)
                                            .foregroundStyle(StudyColor.ink)
                                        if let reading = example.reading {
                                            Text(reading)
                                                .font(.headline)
                                                .foregroundStyle(StudyColor.accent)
                                        }
                                        Text(example.meaning)
                                            .font(.subheadline)
                                            .foregroundStyle(StudyColor.muted)
                                    }
                                }
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(StudyColor.canvas, in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .studyCard(StudyColor.surface)
                }
            }

            if let points = recap?.points ?? guide.map({ [$0.summary] }) {
                VStack(alignment: .leading, spacing: 10) {
                    Label("핵심 정리", systemImage: "bookmark.fill")
                        .sectionTitle()
                        .foregroundStyle(StudyColor.accent)
                    ForEach(points, id: \.self) { point in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text("•")
                                .foregroundStyle(StudyColor.accent)
                                .accessibilityHidden(true)
                            StudyMixedText(value: point)
                                .foregroundStyle(StudyColor.ink)
                        }
                    }
                }
                .studyCard(StudyColor.leaf, border: StudyColor.accent.opacity(0.25))
            }
            grammarSource(guide: guide, recap: recap)
            LessonSources(showsVerseNote: chapter.id == 2)
        }
        .navigationTitle("문법 설명")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func grammarSource(guide: GrammarGuide?, recap: GrammarGuide.Recap?) -> some View {
        if let guide, guide.pages.isEmpty {
            if let handout = URL(string: "https://hebrew.billmounce.com/BasicsBiblicalHebrew-12.pdf") {
                Link("Pratico·Van Pelt · 동사 입문 자료", destination: handout)
                    .font(.footnote)
            }
        } else if let book = URL(string: "https://product.kyobobook.co.kr/detail/S000221581714") {
            if let guide {
                Link("『베이직 히브리어 문법』 \(guide.pages)", destination: book)
                    .font(.footnote)
            }
            if let recap {
                Text("요약 참고 · \(recap.pages)")
                    .font(.footnote)
                    .foregroundStyle(StudyColor.muted)
            }
        }
    }

    private var vowelIntroduction: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("왜 모음 부호를 배울까요?").sectionTitle()
            Text("옛 히브리어 글에서는 주로 자음만 적었습니다. 모음 소리는 있었고, 읽는 사람은 전해 내려온 발음과 문맥을 바탕으로 모음을 채워 읽었습니다. 후대에는 발음을 더 정확히 전하려고 자음의 위나 아래, 글자 안쪽에 부호를 붙였습니다. 이 부호를 익히면 같은 자음도 어떤 모음과 함께 읽는지 알 수 있습니다.")
                .foregroundStyle(StudyColor.ink)
            ForEach(lesson.concepts, id: \.self) { concept in
                StudyMixedText(value: concept, highlightVowels: true)
                    .foregroundStyle(StudyColor.ink)
            }
        }
        .studyCard(StudyColor.surface)
    }
}

private struct GrammarComparisonTable: View {
    let comparison: GrammarGuide.Comparison
    var copiesForms = false
    @Environment(\.dynamicTypeSize) private var dynamicType

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(comparison.title).sectionTitle()

            if dynamicType.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(comparison.firstLabel)
                        Spacer()
                        Text(comparison.secondLabel)
                    }
                    .font(.caption.bold())
                    .foregroundStyle(StudyColor.muted)

                    ForEach(comparison.rows, id: \.label) { row in
                        Divider().overlay(StudyColor.line)
                        VStack(alignment: .leading, spacing: 8) {
                            Text(row.label)
                                .font(.subheadline.bold())
                                .foregroundStyle(StudyColor.ink)
                            HStack(alignment: .top, spacing: 12) {
                                ComparisonHebrewCell(cell: row.first, label: comparison.firstLabel, copies: copiesForms)
                                    .frame(maxWidth: .infinity, alignment: .trailing)
                                ComparisonHebrewCell(cell: row.second, label: comparison.secondLabel, copies: copiesForms)
                                    .frame(maxWidth: .infinity, alignment: .trailing)
                            }
                            if let note = row.note {
                                StudyMixedText(value: note, relativeTo: .subheadline)
                                    .font(.footnote)
                                    .foregroundStyle(StudyColor.muted)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(comparison.columnLabel)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(comparison.firstLabel)
                            .frame(minWidth: 78, alignment: .trailing)
                        Text(comparison.secondLabel)
                            .frame(minWidth: 88, alignment: .trailing)
                    }
                    .font(.caption.bold())
                    .foregroundStyle(StudyColor.muted)

                    ForEach(comparison.rows, id: \.label) { row in
                        Divider().overlay(StudyColor.line)
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(alignment: .top, spacing: 8) {
                                Text(row.label)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(StudyColor.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                ComparisonHebrewCell(cell: row.first, label: comparison.firstLabel, copies: copiesForms)
                                    .frame(minWidth: 78, alignment: .trailing)
                                ComparisonHebrewCell(cell: row.second, label: comparison.secondLabel, copies: copiesForms)
                                    .frame(minWidth: 88, alignment: .trailing)
                            }
                            if let note = row.note {
                                StudyMixedText(value: note, relativeTo: .subheadline)
                                    .font(.footnote)
                                    .foregroundStyle(StudyColor.muted)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            }

            Divider().overlay(StudyColor.line)
            StudyMixedText(value: comparison.note, relativeTo: .subheadline)
                .font(.subheadline)
                .foregroundStyle(StudyColor.muted)
        }
        .studyCard(StudyColor.surface)
    }

}

private struct ComparisonHebrewCell: View {
    let cell: GrammarGuide.Comparison.Cell
    let label: String
    let copies: Bool
    @State private var copied = false

    var body: some View {
        VStack(alignment: .trailing, spacing: 2) {
            let hebrew = HebrewText(value: cell.hebrew, compact: true, fillsWidth: false, endingStart: cell.endingStart)
                .foregroundStyle(StudyColor.ink)
            if copies {
                hebrew.modifier(HebrewCopyGesture(value: cell.hebrew, copied: $copied))
            } else {
                hebrew
            }
            if let reading = cell.reading {
                Text(reading)
                    .font(.caption)
                    .foregroundStyle(StudyColor.muted)
            }
            if copied {
                Text("복사됨").font(.caption.bold()).foregroundStyle(StudyColor.accent)
            }
        }
        .accessibilityElement(children: copies ? .contain : .combine)
        .accessibilityHint(label)
    }
}

struct IrregularNounScreen: View {
    var body: some View {
        StudyScroll(spacing: 16) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "lightbulb.fill")
                    .font(.subheadline)
                    .foregroundStyle(StudyColor.warmAccent)
                    .padding(.top, 2)
                    .accessibilityHidden(true)
                Text("끝모양은 성을 짐작하는 단서입니다. 성·단수형·복수형을 함께 익혀 두세요. 히브리어 단어를 두 번 탭하면 복사됩니다.")
                    .font(.subheadline)
                    .foregroundStyle(StudyColor.ink)
            }
            .studyCard(StudyColor.warmTint, border: StudyColor.warmAccent.opacity(0.25), padding: 14)

            GrammarComparisonTable(comparison: GrammarGuide.irregularNouns, copiesForms: true)
            Text("참고 · 『베이직 히브리어 문법』 60–63쪽")
                .font(.footnote)
                .foregroundStyle(StudyColor.muted)
            LessonSources(showsVerseNote: false)
        }
        .navigationTitle("불규칙 명사 정리")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct NounEndingTable: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("기본 어미 비교").sectionTitle()
                Text("어미는 낱말 끝에 붙는 부분입니다. 아래 예시에서는 어미만 빨간색입니다.")
                    .font(.subheadline)
                    .foregroundStyle(StudyColor.muted)
            }
            formsTable(NounEndingExample.all)

            Divider().overlay(StudyColor.line).padding(.vertical, 4)

            Text("날의 단수·복수·쌍수").font(.headline).accessibilityAddTraits(.isHeader)
            formsTable(NounEndingExample.dayForms)
        }
        .studyCard(StudyColor.surface)
        .accessibilityIdentifier("noun-ending-table")
    }

    private func formsTable(_ examples: [NounEndingExample]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("성과 수")
                Spacer()
                Text("예시 · 한글 읽기")
            }
            .font(.caption.bold())
            .foregroundStyle(StudyColor.muted)

            ForEach(examples, id: \.form) { example in
                Divider().overlay(StudyColor.line)
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(example.form.rawValue)
                            .font(.subheadline.bold())
                            .foregroundStyle(StudyColor.ink)
                        if example.form == .masculineSingular {
                            Text("∅ · 어미 없음")
                                .font(.caption)
                                .foregroundStyle(StudyColor.muted)
                        }
                    }
                    Spacer(minLength: 8)
                    VStack(alignment: .trailing, spacing: 3) {
                        HebrewText(value: example.hebrew, compact: true, fillsWidth: false, endingStart: example.endingStart)
                            .foregroundStyle(StudyColor.ink)
                        Text("\(example.reading) · \(example.meaning)")
                            .font(.caption)
                            .foregroundStyle(StudyColor.muted)
                            .multilineTextAlignment(.trailing)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }
}

struct ChapterLearningScreen: View {
    let chapter: Chapter
    let lesson: Lesson

    var body: some View {
        StudyScroll(spacing: 16) {
            LessonExamples(examples: lesson.examples, showsPronunciation: false,
                           copyStyle: chapter.id == 4 ? .doubleTap : .button)
            LessonSources(showsVerseNote: true)
        }
        .navigationTitle("\(chapter.id)장 학습")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct LessonExamples: View {
    let examples: [Lesson.Example]
    let showsPronunciation: Bool
    let copyStyle: ExampleCard.CopyStyle

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(showsPronunciation ? "발음 연습" : "예문과 형태 분석").sectionTitle()
            if showsPronunciation {
                Text("한글 표기를 참고해 소리 내어 읽어 보세요.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ForEach(examples.indices, id: \.self) { index in
                ExampleCard(example: examples[index], highlightVowels: showsPronunciation,
                            copyStyle: copyStyle)
            }
        }
    }
}

private struct LessonSources: View {
    let showsVerseNote: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            NavigationLink("학습 자료와 출처", value: StudyRoute.support)
                .font(.headline)
                .accessibilityIdentifier("study-chapter-sources")
            if showsVerseNote {
                Text("성경 예문은 웨스트민스터 레닌그라드 사본을 바탕으로 낭송 부호를 생략했습니다. 한국어 해석과 풀이는 학습용입니다.")
                    .foregroundStyle(.secondary)
            }
        }
        .font(.footnote)
    }
}

private struct VowelReference: View {
    private static let heVowelLetters: [VowelTable.Row] = [
        .init(name: "카메츠-헤", glyph: "אָה", family: .a),
        .init(name: "체레-헤", glyph: "אֵה", family: .e),
        .init(name: "세골-헤", glyph: "אֶה", family: .e),
        .init(name: "홀렘-헤", glyph: "אֹה", family: .o),
    ]

    private static let yodVowelLetters: [VowelTable.Row] = [
        .init(name: "체레-요드", glyph: "אֵי", family: .e),
        .init(name: "세골-요드", glyph: "אֶי", family: .e),
    ]

    private static let vowelLetterRows: [VowelSummaryTable.Row] = [
        .init(title: "헤", glyph: "ה", entries: heVowelLetters),
        .init(title: "바브", glyph: "ו", entries: HebrewVowel.all
            .filter { $0.usesVowelLetter && $0.sound != .i }.map { .init($0) }),
        .init(title: "요드", glyph: "י", entries: yodVowelLetters + HebrewVowel.all
            .filter { $0.usesVowelLetter && $0.sound == .i }.map { .init($0) }),
    ]

    private static let basicSummaryRows: [VowelSummaryTable.Row] = HebrewVowel.Category.allCases.map { category in
        let entries = HebrewVowel.all.filter { $0.category == category && !$0.usesVowelLetter }.map { vowel in
            // In the summary, qamats and qatan use the same printed sign.
            VowelTable.Row(vowel, glyph: category == .short && vowel.sound == .o ? "אָ" : nil)
        }
        return .init(title: category.rawValue, entries: entries)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("모음표 요약").sectionTitle()
            VowelSummaryTable(rows: Self.basicSummaryRows)
            Text("—는 해당하는 기본 부호가 없다는 뜻입니다. 히렉-요드와 슈렉처럼 모음 문자가 결합한 형태는 아래 표에서 볼 수 있습니다.")
                .font(.subheadline)
                .foregroundStyle(StudyColor.ink)

            Text("모음표").sectionTitle()
            Text("빨간색은 모음 부호입니다. a·e·i·o·u는 소리 계열이고 한글은 가까운 소리를 나타냅니다.")
                .foregroundStyle(StudyColor.ink)

            ForEach(HebrewVowel.Category.allCases, id: \.self) { category in
                Text(category.rawValue).font(.headline).accessibilityAddTraits(.isHeader)
                VowelTable(rows: HebrewVowel.all.filter { $0.category == category && !$0.usesVowelLetter }
                    .map { VowelTable.Row($0) })
            }

            Text("모음 문자").sectionTitle()
            StudyMixedText(value: "ה(헤), ו(바브), י(요드)는 모음 소리를 나타내는 데에도 쓰입니다. 모음 부호와 이 글자들이 함께 쓰이는 표기를 비교해 보세요.")
                .foregroundStyle(StudyColor.ink)
            Text("모음 문자 요약표").font(.headline).accessibilityAddTraits(.isHeader)
            VowelSummaryTable(rows: Self.vowelLetterRows)
            VowelTable(rows: Self.vowelLetterRows.flatMap(\.entries))

            DisclosureGroup("카메츠와 카메츠-하투프") {
                VStack(alignment: .leading, spacing: 8) {
                    Text("카메츠와 카메츠-하투프는 같은 모양으로 적히는 경우가 많습니다. 먼저 음절의 끝과 강세를 확인하세요. 닫힌 음절은 자음으로 끝나고, 강세는 소리 내어 읽을 때 힘을 주는 자리입니다.")
                    Text("일반적으로 닫힌 음절에 강세가 없으면 카메츠-하투프(오)로 읽습니다. 열린 음절이나 강세가 있는 닫힌 음절에서는 카메츠(아)로 읽습니다.")
                    HebrewText(value: "חׇכְמָה", vowelOffset: 1)
                    StudyMixedText(value: "앞 음절 חׇכְ(호크)는 자음으로 끝나고 강세가 없어 첫 모음이 카메츠-하투프입니다.")
                    StudyMixedText(value: "뒤 음절 מָה(마)는 강세를 받고 모음으로 끝나므로 카메츠로 읽습니다.")
                    StudyMixedText(value: "יָד(야드)는 자음으로 끝나지만 한 음절 전체에 강세가 있어 카메츠로 읽습니다.")
                    StudyMixedText(value: "하테프-카메츠 אֳ는 쉐바와 카메츠가 결합한 별도의 축약 모음입니다.",
                                   highlightVowels: true)
                }
                .padding(.top, 8)
            }
            .studyCard(StudyColor.surface)

            DisclosureGroup("발음하는 쉐바와 묵음 쉐바") {
                VStack(alignment: .leading, spacing: 8) {
                    HebrewText(value: "שְׁמוֹ    מִזְמוֹר", highlightVowels: true)
                    Text("쉐바는 글자 밑의 세로 두 점입니다. ‘그의 이름’의 첫 쉐바는 발음하고, ‘노래’의 자인 아래 쉐바는 묵음입니다. 쉐바는 위 모음표의 세 유형 밖에서 다룹니다.")
                }
                .padding(.top, 8)
            }
            .studyCard(StudyColor.surface)

            Text("참고 · 『베이직 히브리어 문법』 36–40쪽, 49쪽")
                .font(.footnote)
                .foregroundStyle(StudyColor.muted)
            if let source = URL(string: "https://drbarrick.org/wp-content/uploads/2017/01/B_B_Hebrew_Grammar_2012.pdf") {
                Link("추가 읽기 · Barrick & Busenitz", destination: source)
                    .font(.footnote)
            }
        }
    }
}

private struct VowelSummaryTable: View {
    struct Row: Identifiable {
        let title: String
        var glyph: String?
        let entries: [VowelTable.Row]
        var id: String { title }
    }

    let rows: [Row]
    @ScaledMetric(relativeTo: .caption) private var cellWidth = 53.0
    @ScaledMetric(relativeTo: .caption) private var rowLabelWidth = 38.0

    private let sounds = HebrewVowel.Sound.allCases

    var body: some View {
        ScrollView(.horizontal) {
            Grid(horizontalSpacing: 4, verticalSpacing: 8) {
                GridRow {
                    Text("분류").frame(width: rowLabelWidth)
                    ForEach(sounds, id: \.self) { sound in
                        Text(sound.rawValue).frame(width: cellWidth)
                    }
                }
                .font(.caption.bold())
                .foregroundStyle(StudyColor.muted)
                .accessibilityHidden(true)

                ForEach(rows) { row in
                    Divider().overlay(StudyColor.line).gridCellUnsizedAxes(.horizontal)
                    GridRow(alignment: .top) {
                        VStack(spacing: 2) {
                            if let glyph = row.glyph {
                                HebrewText(value: glyph, compact: true, fillsWidth: false).fixedSize()
                            }
                            Text(row.title).font(.caption.bold()).multilineTextAlignment(.center)
                        }
                        .frame(width: rowLabelWidth)
                        .accessibilityHidden(true)
                        ForEach(sounds, id: \.self) { sound in
                            cell(row: row, sound: sound)
                        }
                    }
                }
            }
        }
        .studyCard(StudyColor.surface)
    }

    private func cell(row: Row, sound: HebrewVowel.Sound) -> some View {
        let entries = row.entries.filter { $0.family == sound }
        return VStack(spacing: 8) {
            if entries.isEmpty {
                Text("—")
                    .font(.caption)
                    .foregroundStyle(StudyColor.muted)
                    .accessibilityHidden(true)
            }
            ForEach(entries) { entry in
                VStack(spacing: 2) {
                    HebrewText(value: entry.glyph, compact: true, fillsWidth: false, highlightVowels: true)
                        .fixedSize(horizontal: true, vertical: false)
                    Text(entry.name)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(row.title), \(sound.rawValue) 계열, \(entry.name), \(entry.pronunciation)")
                .accessibilityIdentifier("vowel-summary-\(entry.name)")
            }
        }
        .frame(width: cellWidth)
    }
}

private struct VowelTable: View {
    struct Row: Identifiable {
        let name: String
        let glyph: String
        let family: HebrewVowel.Sound
        let pronunciation: String
        var sound: String { "\(family.rawValue) · \(pronunciation)" }
        var id: String { name }

        init(name: String, glyph: String, family: HebrewVowel.Sound, pronunciation: String? = nil) {
            self.name = name
            self.glyph = glyph
            self.family = family
            self.pronunciation = pronunciation ?? family.korean
        }

        init(_ vowel: HebrewVowel, glyph: String? = nil) {
            self.init(name: vowel.name, glyph: glyph ?? vowel.example,
                      family: vowel.sound, pronunciation: vowel.pronunciation)
        }
    }

    let rows: [Row]
    @Environment(\.dynamicTypeSize) private var dynamicType
    @ScaledMetric(relativeTo: .title) private var glyphWidth = 60.0
    @ScaledMetric(relativeTo: .subheadline) private var soundWidth = 72.0

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !dynamicType.isAccessibilitySize {
                HStack(spacing: 12) {
                    Text("모음 이름").frame(maxWidth: .infinity, alignment: .leading)
                    Text("표기").frame(width: glyphWidth)
                    Text("계열 · 소리").frame(width: soundWidth, alignment: .trailing)
                }
                .font(.caption.bold())
                .foregroundStyle(StudyColor.muted)
                .accessibilityHidden(true)
                Divider().overlay(StudyColor.line)
            }

            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                if index > 0 {
                    Divider().overlay(StudyColor.line.opacity(0.6))
                }
                Group {
                    if dynamicType.isAccessibilitySize {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(row.name).font(.headline)
                            glyph(row)
                            Text("계열 · 소리 \(row.sound)")
                        }
                    } else {
                        HStack(spacing: 12) {
                            Text(row.name).frame(maxWidth: .infinity, alignment: .leading)
                            glyph(row).frame(width: glyphWidth)
                            Text(row.sound)
                                .foregroundStyle(StudyColor.muted)
                                .frame(width: soundWidth, alignment: .trailing)
                        }
                        .font(.subheadline)
                    }
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("vowel-learning-row-\(row.name)")
            }
        }
        .studyCard(StudyColor.surface)
    }

    private func glyph(_ row: Row) -> some View {
        HebrewText(value: row.glyph, compact: true, fillsWidth: false, highlightVowels: true)
            .fixedSize(horizontal: true, vertical: false)
    }
}

private struct ExampleCard: View {
    enum CopyStyle { case none, button, doubleTap }

    let example: Lesson.Example
    var highlightVowels = false
    var copyStyle = CopyStyle.button
    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 8) {
                if let source = example.source {
                    Link(destination: source) {
                        HStack(spacing: 4) {
                            Text(example.reference)
                            Image(systemName: "arrow.up.right")
                                .font(.caption2.weight(.semibold))
                                .accessibilityHidden(true)
                        }
                        .font(.caption.bold())
                        .foregroundStyle(StudyColor.accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(StudyColor.leaf, in: Capsule())
                    }
                    .accessibilityLabel(example.reference)
                    .accessibilityHint("Sefaria에서 본문 열기")
                } else {
                    StudyCapsuleBadge(
                        text: example.pronunciation == nil ? example.reference : "모음 소리 비교",
                        foreground: StudyColor.accent,
                        background: StudyColor.leaf
                    )
                }
                Spacer(minLength: 8)
                if copyStyle == .doubleTap {
                    if copied {
                        Label("복사됨", systemImage: "checkmark")
                            .font(.caption.bold())
                            .foregroundStyle(StudyColor.accent)
                            .accessibilityIdentifier("example-copied")
                    } else {
                        Text("두 번 탭해 복사")
                            .font(.caption)
                            .foregroundStyle(StudyColor.muted)
                            .accessibilityHidden(true)
                    }
                }
            }

            let hebrew = HebrewText(value: example.hebrew, highlightVowels: highlightVowels)
                .foregroundStyle(StudyColor.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(StudyColor.canvas, in: RoundedRectangle(cornerRadius: 12))
                .accessibilityIdentifier("example-text")
            if copyStyle == .doubleTap {
                hebrew.modifier(HebrewCopyGesture(value: example.hebrew, copied: $copied))
            } else {
                hebrew
            }

            if let pronunciation = example.pronunciation {
                Text(pronunciation).font(.title2.bold()).foregroundStyle(StudyColor.ink)
                Text(example.meaning).font(.subheadline).foregroundStyle(StudyColor.muted)
            } else {
                StudyMixedText(value: example.meaning, relativeTo: .headline, highlightVowels: highlightVowels)
                    .font(.headline)
                    .foregroundStyle(StudyColor.ink)
                StudyMixedText(value: example.analysis, relativeTo: .subheadline, highlightVowels: highlightVowels)
                    .font(.subheadline)
                    .foregroundStyle(StudyColor.muted)
            }

            if copyStyle == .button {
                Button {
                    UIPasteboard.general.string = example.hebrew
                    copied = true
                    AccessibilityNotification.Announcement("히브리어를 복사했습니다").post()
                } label: {
                    Label(copied ? "복사됨" : "히브리어 복사", systemImage: copied ? "checkmark" : "doc.on.doc")
                        .font(.subheadline.weight(.medium))
                        .padding(.vertical, 4)
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("copy-example")
            }
        }
        .studyCard(StudyColor.surface)
    }
}

struct AlphabetQuizScreen: View {
    let chapter: Chapter
    let mode: AlphabetQuizMode
    let group: AlphabetGroup
    let submit: (Attempt) -> Void
    @State private var questions: [Lesson.Question]
    @State private var speech: AlphabetSpeech?

    init(chapter: Chapter, mode: AlphabetQuizMode, group: AlphabetGroup,
         review: Attempt? = nil, submit: @escaping (Attempt) -> Void) {
        self.chapter = chapter
        self.mode = mode
        self.group = group
        self.submit = submit
        _questions = State(initialValue: review?.missedPracticeQuestions ?? mode.makeQuestions(group: group))
        _speech = State(initialValue: mode == .listen ? AlphabetSpeech() : nil)
    }

    var body: some View {
        PracticeScreen(chapter: chapter, questions: questions, alphabetMode: mode,
                       alphabetGroup: group, speech: speech, submit: submit)
    }
}

struct NounQuizScreen: View {
    let chapter: Chapter
    let mode: NounQuizMode
    let submit: (Attempt) -> Void
    @State private var questions: [Lesson.Question]

    init(chapter: Chapter, mode: NounQuizMode, review: Attempt? = nil, submit: @escaping (Attempt) -> Void) {
        self.chapter = chapter
        self.mode = mode
        self.submit = submit
        _questions = State(initialValue: review?.missedPracticeQuestions ?? mode.makeQuestions())
    }

    var body: some View {
        PracticeScreen(chapter: chapter, questions: questions, nounMode: mode, submit: submit)
    }
}

struct VowelQuizScreen: View {
    let chapter: Chapter
    let mode: VowelQuizMode
    let submit: (Attempt) -> Void
    @State private var questions: [Lesson.Question]

    init(chapter: Chapter, mode: VowelQuizMode, review: Attempt? = nil, submit: @escaping (Attempt) -> Void) {
        self.chapter = chapter
        self.mode = mode
        self.submit = submit
        _questions = State(initialValue: review?.missedPracticeQuestions ?? mode.makeQuestions())
    }

    var body: some View {
        PracticeScreen(chapter: chapter, questions: questions, vowelMode: mode, submit: submit)
    }
}

struct VowelRecallScreen: View {
    var body: some View {
        RecallPracticeScreen(
            cards: HebrewVowel.all.map {
                RecallCard(glyph: $0.display, name: $0.name, context: $0.context,
                           sound: "\($0.pronunciation) · \($0.sound.rawValue)",
                           details: [$0.category.rawValue], vowelOffset: $0.displayVowelOffset,
                           explanation: $0.recallExplanation)
            },
            isVowel: true
        )
    }
}

struct AlphabetSpeech {
    private let speaker = AVSpeechSynthesizer()

    var voice: AVSpeechSynthesisVoice? {
        let environment = ProcessInfo.processInfo.environment
        if environment["STUDY_TEST_DEFAULTS"] != nil && environment["STUDY_TEST_NO_HEBREW_VOICE"] == "1" {
            return nil
        }
        return AVSpeechSynthesisVoice(language: "he-IL")
    }

    func play(_ name: String) -> Bool {
        guard let voice else { return false }
        stop()
        let utterance = AVSpeechUtterance(string: name)
        utterance.voice = voice
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.8
        speaker.speak(utterance)
        return true
    }

    func stop() {
        speaker.stopSpeaking(at: .immediate)
    }
}

private struct PracticeOrderPicker: View {
    @Binding var mode: StudyPracticeOrder.Mode

    var body: some View {
        Picker("연습 순서", selection: $mode) {
            ForEach(StudyPracticeOrder.Mode.allCases, id: \.self) { mode in
                Text(mode.rawValue).tag(mode)
            }
        }
        .pickerStyle(.segmented)
    }
}

struct AlphabetRecallScreen: View {
    let group: AlphabetGroup

    var body: some View {
        RecallPracticeScreen(
            cards: group.practiceLetters.map {
                RecallCard(glyph: $0.glyph, name: $0.name,
                           details: $0.pronunciationHint.map { ["한글 읽기 \($0)"] } ?? [], spelling: $0.spokenName)
            },
            isVowel: false
        )
    }
}

private struct RecallCard {
    let glyph: String
    let name: String
    var context: String?
    var sound: String?
    let details: [String]
    var spelling: String?
    var vowelOffset: Int?
    var explanation: String?
}

private struct RecallPracticeScreen: View {
    let cards: [RecallCard]
    let isVowel: Bool
    @State private var ordering: StudyPracticeOrder
    @State private var index = 0
    @State private var revealed = false

    init(cards: [RecallCard], isVowel: Bool) {
        self.cards = cards
        self.isVowel = isVowel
        _ordering = State(initialValue: StudyPracticeOrder(count: cards.count))
    }

    private var identifier: String { isVowel ? "vowel-recall" : "alphabet-recall" }
    private var current: RecallCard? {
        ordering.positions.indices.contains(index) ? cards[ordering.positions[index]] : nil
    }

    private var mode: Binding<StudyPracticeOrder.Mode> {
        Binding(
            get: { ordering.mode },
            set: { ordering.select($0, keeping: index == 0 && !revealed ? 0 : min(index + 1, cards.count)) }
        )
    }

    var body: some View {
        StudyScroll(spacing: 16) {
            PracticeOrderPicker(mode: mode).accessibilityIdentifier("\(identifier)-order")
            if let card = current {
                HStack(alignment: .firstTextBaseline) {
                    Text(isVowel ? "이름, 한글 소리, 분류를 떠올려 보세요." : "이 글자의 이름을 먼저 말해 보세요.")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(StudyColor.muted)
                    Spacer(minLength: 8)
                    StudyCapsuleBadge(
                        text: "\(isVowel ? "카드" : "글자") \(index + 1) / \(cards.count)",
                        foreground: StudyColor.accent,
                        background: StudyColor.leaf
                    )
                }

                if let context = card.context {
                    Text(context)
                        .font(.subheadline)
                        .foregroundStyle(StudyColor.muted)
                }

                VStack(spacing: 12) {
                    HebrewText(value: card.glyph, centered: true, vowelOffset: card.vowelOffset)
                        .foregroundStyle(StudyColor.ink)
                        .padding(.vertical, revealed ? 8 : 28)
                        .accessibilityIdentifier("\(identifier)-\(isVowel ? "example" : "glyph")")
                    if revealed {
                        Divider().overlay(StudyColor.accent.opacity(0.2))
                        Text(card.name)
                            .font(.title2.bold())
                            .foregroundStyle(StudyColor.ink)
                            .frame(maxWidth: .infinity)
                            .accessibilityIdentifier("\(identifier)-answer")
                        if let sound = card.sound {
                            Text(sound)
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(StudyColor.accent)
                        }
                        ForEach(card.details, id: \.self) { detail in
                            StudyCapsuleBadge(
                                text: detail,
                                foreground: StudyColor.accent,
                                background: StudyColor.surface
                            )
                        }
                        if let explanation = card.explanation {
                            StudyMixedText(value: explanation, relativeTo: .subheadline)
                                .font(.subheadline)
                                .foregroundStyle(StudyColor.muted)
                                .multilineTextAlignment(.center)
                        }
                        if let spelling = card.spelling {
                            HebrewText(value: spelling, compact: true, centered: true, fillsWidth: false)
                                .foregroundStyle(StudyColor.ink)
                                .fixedSize(horizontal: true, vertical: false)
                        }
                    }
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 230)
                .studyCard(
                    revealed ? StudyColor.leaf : StudyColor.surface,
                    border: revealed ? StudyColor.accent.opacity(0.35) : StudyColor.line,
                    padding: 22
                )
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    Label(isVowel ? "모음 카드 완료" : "이름 말하기 완료", systemImage: "checkmark.circle.fill")
                        .sectionTitle()
                        .foregroundStyle(StudyColor.accent)
                        .accessibilityIdentifier("\(identifier)-complete")
                    Text("학습한 형태 \(cards.count)개를 모두 확인했습니다.")
                        .foregroundStyle(StudyColor.muted)
                    Button("처음부터 다시 보기") {
                        ordering.restart()
                        index = 0
                        revealed = false
                    }
                    .buttonStyle(RaisedAction())
                }
                .studyCard(StudyColor.leaf, border: StudyColor.accent.opacity(0.25))
            }
        }
        .sensoryFeedback(.selection, trigger: revealed)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if current != nil {
                VStack(spacing: 0) {
                    Divider().overlay(StudyColor.line)
                    Button(revealed ? "다음" : "정답 보기") {
                        if revealed {
                            revealed = false
                            index += 1
                        } else {
                            revealed = true
                        }
                    }
                    .buttonStyle(RaisedAction())
                    .accessibilityIdentifier("\(identifier)-action")
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                }
                .background(StudyColor.canvas)
            }
        }
        .navigationTitle(isVowel ? "모음 카드" : "이름 말해 보기")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct HandwritingScreen: View {
    struct Prompt {
        let name: String
        let glyph: String
        var vowelOffset: Int?
    }

    let items: [Prompt]
    let isVowel: Bool
    @State private var ordering: StudyPracticeOrder
    @State private var hasWritten = false
    @State private var index = 0
    @State private var strokes: [[CGPoint]] = []
    @State private var currentStroke: [CGPoint] = []
    @State private var finished = false
    @State private var showsExample = true

    init(items: [Prompt], isVowel: Bool = false) {
        self.items = items
        self.isVowel = isVowel
        _ordering = State(initialValue: StudyPracticeOrder(count: items.count))
    }

    private var mode: Binding<StudyPracticeOrder.Mode> {
        Binding(
            get: { ordering.mode },
            set: { ordering.select($0, keeping: finished ? items.count : index == 0 && !hasWritten ? 0 : index + 1) }
        )
    }

    private var example: Prompt { items[ordering.positions[index]] }
    private var isLast: Bool { index == items.count - 1 }
    private var unit: String { isVowel ? "모음" : "글자" }
    private var identifier: String { isVowel ? "vowel-writing" : "alphabet-writing" }

    var body: some View {
        StudyScroll(horizontalPadding: 14, spacing: 14) {
            PracticeOrderPicker(mode: mode).accessibilityIdentifier("\(identifier)-order")
            if finished {
                VStack(alignment: .leading, spacing: 14) {
                    Label("쓰기 연습 완료", systemImage: "checkmark.circle.fill")
                        .sectionTitle()
                        .foregroundStyle(StudyColor.accent)
                        .accessibilityIdentifier("\(identifier)-complete")
                    Text(isVowel ? "\(items.count)개 모음 세트를 마쳤습니다." : "\(items.count)개 형태의 쓰기를 마쳤습니다.")
                        .foregroundStyle(StudyColor.muted)
                    Button("처음부터 다시 쓰기") {
                        ordering.restart()
                        hasWritten = false
                        index = 0
                        finished = false
                    }
                    .buttonStyle(RaisedAction())
                }
                .studyCard(StudyColor.leaf, border: StudyColor.accent.opacity(0.25))
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            StudyCapsuleBadge(
                                text: "\(unit) \(index + 1) / \(items.count)",
                                foreground: StudyColor.accent,
                                background: StudyColor.leaf
                            )
                            Text(example.name)
                                .font(.title2.bold())
                                .foregroundStyle(StudyColor.ink)
                                .accessibilityAddTraits(.isHeader)
                            Text(writingHint)
                                .font(.footnote)
                                .foregroundStyle(StudyColor.muted)
                        }
                        Spacer(minLength: 8)
                        VStack(alignment: .trailing, spacing: 6) {
                            exampleGlyph
                                .fixedSize(horizontal: true, vertical: false)
                                .frame(minWidth: 64, minHeight: 54)
                                .padding(.horizontal, 10)
                                .background(StudyColor.leaf, in: RoundedRectangle(cornerRadius: 12))
                            exampleToggle
                        }
                    }
                }
                .studyCard(StudyColor.surface, padding: 14)

                drawingPad
                HStack(spacing: 12) {
                    Button(action: clearDrawing) {
                        Label("지우기", systemImage: "eraser")
                            .frame(minHeight: 44)
                    }
                    .buttonStyle(.bordered)
                    .disabled(strokes.isEmpty)
                    .accessibilityLabel("지우기")
                    .accessibilityIdentifier("\(identifier)-clear")
                    Spacer()
                    Button {
                        clearDrawing()
                        if isLast {
                            finished = true
                        } else {
                            index += 1
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Text(isLast ? "쓰기 완료" : "다음 \(unit)")
                            Image(systemName: isLast ? "checkmark" : "arrow.right")
                                .font(.footnote.weight(.semibold))
                                .accessibilityHidden(true)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(StudyColor.button)
                    .accessibilityLabel(isLast ? "쓰기 완료" : "다음 \(unit)")
                    .accessibilityIdentifier("\(identifier)-next")
                }
                .controlSize(.large)
                .tint(StudyColor.accent)
            }
        }
        .navigationTitle(isVowel ? "모음점 써 보기" : "손가락으로 쓰기")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var writingHint: String {
        if isVowel {
            return showsExample
                ? "자음과 모음점을 예시처럼 쓰고 점의 위치를 직접 비교하세요."
                : "이름만 보고 써 보세요. 다 쓴 뒤 예시를 열어 직접 비교할 수 있어요."
        }
        return showsExample ? "아래 칸에 알파벳을 따라 써 보세요." : "이름을 보고 알파벳을 써 보세요."
    }

    private var exampleGlyph: some View {
        HebrewText(value: example.glyph, fillsWidth: false, vowelOffset: example.vowelOffset)
            .foregroundStyle(StudyColor.ink)
            .opacity(showsExample ? 1 : 0)
            .accessibilityHidden(!showsExample)
            .accessibilityIdentifier("\(identifier)-example")
    }

    private var exampleToggle: some View {
        Button(showsExample ? (isVowel ? "모음 예시 숨기기" : "알파벳 숨기기")
                            : (isVowel ? "모음 예시 보기" : "알파벳 보기")) {
            showsExample.toggle()
        }
        .font(.caption.weight(.semibold))
        .buttonStyle(.bordered)
        .accessibilityIdentifier("\(identifier)-toggle-example")
    }

    private var drawingPad: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                let guideStyle = StrokeStyle(lineWidth: 1, dash: [5, 5])
                let guideColor = StudyColor.line
                var hLine = Path()
                hLine.move(to: CGPoint(x: 16, y: size.height * 0.5))
                hLine.addLine(to: CGPoint(x: size.width - 16, y: size.height * 0.5))
                context.stroke(hLine, with: .color(guideColor), style: guideStyle)

                var vLine = Path()
                vLine.move(to: CGPoint(x: size.width * 0.5, y: 16))
                vLine.addLine(to: CGPoint(x: size.width * 0.5, y: size.height - 16))
                context.stroke(vLine, with: .color(guideColor), style: guideStyle)

                var baseLine = Path()
                baseLine.move(to: CGPoint(x: 16, y: size.height * 0.74))
                baseLine.addLine(to: CGPoint(x: size.width - 16, y: size.height * 0.74))
                context.stroke(baseLine, with: .color(StudyColor.accent.opacity(0.22)),
                               style: StrokeStyle(lineWidth: 1))

                for stroke in strokes + [currentStroke] {
                    guard let first = stroke.first else { continue }
                    let start = CGPoint(x: first.x * size.width, y: first.y * size.height)
                    if stroke.count == 1 {
                        let dot = CGRect(x: start.x - 2.5, y: start.y - 2.5, width: 5, height: 5)
                        context.fill(Path(ellipseIn: dot), with: .color(StudyColor.ink))
                    } else {
                        var path = Path()
                        path.move(to: start)
                        for point in stroke.dropFirst() {
                            path.addLine(to: CGPoint(x: point.x * size.width, y: point.y * size.height))
                        }
                        context.stroke(path, with: .color(StudyColor.ink),
                                       style: StrokeStyle(lineWidth: 4.5, lineCap: .round, lineJoin: .round))
                    }
                }
            }
            .background(StudyColor.surface)
            .clipShape(.rect(cornerRadius: StudyMetrics.cardRadius))
            .overlay {
                RoundedRectangle(cornerRadius: StudyMetrics.cardRadius)
                    .strokeBorder(StudyColor.line, lineWidth: 1.5)
            }
            .shadow(color: Color.black.opacity(0.03), radius: 3, y: 1)
            .contentShape(Rectangle())
            .highPriorityGesture(DragGesture(minimumDistance: 0)
                .onChanged { value in
                    hasWritten = true
                    let x = value.location.x / max(geometry.size.width, 1)
                    let y = value.location.y / max(geometry.size.height, 1)
                    currentStroke.append(CGPoint(x: min(max(x, 0), 1), y: min(max(y, 0), 1)))
                }
                .onEnded { _ in
                    if !currentStroke.isEmpty {
                        strokes.append(currentStroke)
                        currentStroke = []
                    }
                })
        }
        .frame(height: 320)
        .accessibilityElement()
        .accessibilityLabel("\(unit) 쓰기 공간")
        .accessibilityIdentifier("\(identifier)-pad")
    }

    private func clearDrawing() {
        strokes.removeAll()
        currentStroke.removeAll()
    }
}

struct PracticeScreen: View {
    let chapter: Chapter
    let questions: [Lesson.Question]
    var alphabetMode: AlphabetQuizMode? = nil
    var alphabetGroup: AlphabetGroup? = nil
    var vowelMode: VowelQuizMode? = nil
    var nounMode: NounQuizMode? = nil
    var speech: AlphabetSpeech? = nil
    let submit: (Attempt) -> Void
    @Environment(\.scenePhase) private var scenePhase
    @State private var questionIndex = 0
    @State private var selection: Int?
    @State private var answers: [Int] = []
    @State private var isChecked = false
    @State private var playedQuestion = false
    @State private var correctHaptic = 0
    @State private var wrongHaptic = 0

    private var question: Lesson.Question { questions[questionIndex] }
    private var isLast: Bool { questionIndex == questions.count - 1 }
    private var listening: Bool { alphabetMode == .listen }
    private var feedbackIdentifier: String {
        if vowelMode != nil { return "vowel-feedback" }
        return alphabetMode == nil ? "practice-feedback" : "alphabet-feedback"
    }
    private var spokenAnswer: String? {
        guard listening else { return nil }
        return HebrewLetter.all.first { $0.glyph == question.options[question.correct] }?.spokenName
    }

    var body: some View {
        Group {
            if listening && speech?.voice == nil {
                StudyScroll {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("히브리어 음성을 사용할 수 없어요").sectionTitle()
                            .accessibilityIdentifier("alphabet-listen-no-voice")
                        Text("지금은 글자를 보고 한글 이름을 떠올리는 연습을 할 수 있습니다.")
                            .foregroundStyle(StudyColor.muted)
                        NavigationLink("이름 말해 보기", value: StudyRoute.alphabetRecall(alphabetGroup ?? .all))
                            .buttonStyle(RaisedAction())
                            .accessibilityIdentifier("alphabet-listen-fallback")
                    }
                    .studyCard()
                }
            } else {
                ScrollViewReader { scroll in
                    questionBody
                        .onChange(of: isChecked) { _, checked in
                            if checked { scroll.scrollTo("practice-feedback", anchor: .bottom) }
                        }
                }
            }
        }
        .navigationTitle(alphabetMode?.title ?? vowelMode?.title ?? nounMode?.title ?? "문법 연습")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: selection)
        .sensoryFeedback(.success, trigger: correctHaptic)
        .sensoryFeedback(.error, trigger: wrongHaptic)
        .onDisappear { speech?.stop() }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { speech?.stop() }
        }
    }

    private var questionBody: some View {
        StudyScroll(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(chapter.label)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(StudyColor.muted)
                    Spacer(minLength: 8)
                    Text("문제 \(questionIndex + 1) / \(questions.count)")
                        .font(.caption.bold().monospacedDigit())
                        .foregroundStyle(StudyColor.accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(StudyColor.leaf, in: Capsule())
                }
                StudyProgressBar(value: Double(questionIndex + 1), total: Double(questions.count), height: 6)
                    .accessibilityLabel("연습 진행")
            }

            StudyMixedText(value: question.prompt, relativeTo: .title2)
                .font(.title3.bold())
                .foregroundStyle(StudyColor.ink)
                .accessibilityAddTraits(.isHeader)

            if let spokenAnswer {
                Button(playedQuestion ? "다시 듣기" : "글자 이름 듣기", systemImage: "speaker.wave.2") {
                    if speech?.play(spokenAnswer) == true { playedQuestion = true }
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("alphabet-listen-play")
            }
            if let hebrew = question.hebrew {
                HebrewText(value: hebrew, centered: true,
                           highlightVowels: vowelMode == .wordPronunciation, vowelOffset: question.vowelOffset,
                           showsStandaloneEnding: nounMode == .ending)
                    .foregroundStyle(StudyColor.ink)
                    .padding(.vertical, 12)
                    .studyCard(StudyColor.leaf, border: StudyColor.accent.opacity(0.25), padding: 18)
                    .accessibilityIdentifier("practice-hebrew")
            }

            VStack(spacing: 10) {
                ForEach(question.options.indices, id: \.self) { index in
                    let isSelected = selection == index
                    let isCorrectOption = index == question.correct
                    let showCorrect = isChecked && isCorrectOption
                    let showWrong = isChecked && isSelected && !isCorrectOption
                    let cardFill: Color = showCorrect
                        ? StudyColor.leaf
                        : showWrong
                        ? StudyColor.errorSurface
                        : isSelected
                        ? StudyColor.leaf
                        : StudyColor.surface
                    let cardBorder: Color = showCorrect
                        ? StudyColor.accent
                        : showWrong
                        ? StudyColor.error
                        : isSelected
                        ? StudyColor.accent
                        : StudyColor.line
                    let borderWidth: CGFloat = (showCorrect || showWrong || isSelected) ? 1.8 : 1
                    let iconName: String = showCorrect
                        ? "checkmark.circle.fill"
                        : showWrong
                        ? "xmark.circle.fill"
                        : isSelected
                        ? "largecircle.fill.circle"
                        : "circle"
                    let iconColor: Color = showWrong
                        ? StudyColor.error
                        : (showCorrect || isSelected)
                        ? StudyColor.accent
                        : StudyColor.muted.opacity(0.7)

                    Button {
                        selection = index
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: iconName)
                                .font(.title3)
                                .foregroundStyle(iconColor)
                                .accessibilityHidden(true)
                            AnswerText(value: question.options[index])
                                .foregroundStyle(StudyColor.ink)
                            Spacer(minLength: 4)
                        }
                        .frame(minHeight: 44)
                        .studyCard(cardFill, border: cardBorder, borderWidth: borderWidth, radius: 15, padding: 14)
                        .opacity(isChecked && !showCorrect && !showWrong ? 0.55 : 1)
                    }
                    .buttonStyle(StudyOptionButtonStyle())
                    .disabled(isChecked || (listening && !playedQuestion))
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                    .accessibilityIdentifier("option-\(index)")
                }
            }
            if isChecked {
                let correct = selection == question.correct
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .center, spacing: 10) {
                        Label(correct ? "정답" : "오답",
                              systemImage: correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .font(.headline)
                            .foregroundStyle(correct ? StudyColor.accent : StudyColor.error)
                        Spacer(minLength: 8)
                        AnswerText(value: question.options[question.correct], inline: true)
                            .foregroundStyle(StudyColor.ink)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(StudyColor.surface, in: RoundedRectangle(cornerRadius: 10))
                    }
                    StudyMixedText(value: question.explanation)
                        .font(.subheadline)
                        .foregroundStyle(StudyColor.ink)
                }
                .studyCard(
                    correct ? StudyColor.leaf : StudyColor.errorSurface,
                    border: correct ? StudyColor.accent.opacity(0.35) : StudyColor.error.opacity(0.35),
                    padding: 16
                )
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier(feedbackIdentifier)
                .id("practice-feedback")
            }
        }
        .id(questionIndex)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 0) {
                Divider().overlay(StudyColor.line)
                VStack(spacing: 8) {
                    if isChecked {
                        Button(isLast ? "결과 보기" : "다음 문제") {
                            guard isChecked, let selection else { return }
                            speech?.stop()
                            let updated = answers + [selection]
                            if isLast {
                                submit(Attempt(chapter: chapter.id, answers: updated, questions: questions,
                                               alphabetMode: alphabetMode, alphabetGroup: alphabetGroup, vowelMode: vowelMode,
                                               nounMode: nounMode))
                            } else {
                                answers = updated
                                self.selection = nil
                                isChecked = false
                                playedQuestion = false
                                questionIndex += 1
                            }
                        }
                        .buttonStyle(RaisedAction())
                        .accessibilityIdentifier("continue-answer")
                    }

                    Button("정답 확인") {
                        guard !isChecked, let selection else { return }
                        speech?.stop()
                        isChecked = true
                        if selection == question.correct {
                            correctHaptic += 1
                        } else {
                            wrongHaptic += 1
                        }
                        let outcome = selection == question.correct ? "정답" : "오답"
                        AccessibilityNotification.Announcement("\(outcome). \(question.explanation)").post()
                    }
                    .buttonStyle(RaisedAction())
                    .disabled(selection == nil || isChecked)
                    .accessibilityIdentifier("submit-answer")
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
            }
            .background(StudyColor.canvas)
        }
    }
}

struct StudyMixedText: View {
    let value: String
    var relativeTo: Font.TextStyle = .body
    var highlightVowels = false

    private static let hebrewCharacters = CharacterSet(charactersIn: "\u{0590}"..."\u{05FF}")
        .union(CharacterSet(charactersIn: "\u{FB1D}"..."\u{FB4F}"))

    private static let hebrewRuns = try! NSRegularExpression(
        pattern: #"\p{Hebrew}+(?:[ \t]+\p{Hebrew}+)*"#
    )

    static func isStandaloneHebrew(_ value: String) -> Bool {
        value.unicodeScalars.contains(where: hebrewCharacters.contains)
            && !value.unicodeScalars.contains(where: CharacterSet.alphanumerics.subtracting(hebrewCharacters).contains)
    }

    var body: some View {
        Text(styledValue)
            .accessibilityLabel(Text(value))
    }

    private var styledValue: AttributedString {
        guard let fontName = StudyTypography.hebrewFont else {
            return highlightVowels ? HebrewVowelHighlight.styled(value) : AttributedString(value)
        }

        let size: CGFloat
        switch relativeTo {
        case .title2: size = 24
        case .title3: size = 22
        case .subheadline: size = 17
        default: size = 19
        }
        let hebrewFont = Font.custom(fontName, size: size, relativeTo: relativeTo)
        let matches = Self.hebrewRuns.matches(in: value, range: NSRange(value.startIndex..., in: value))
        var result = AttributedString()
        var end = value.startIndex

        for match in matches {
            guard let range = Range(match.range, in: value) else { continue }
            result += AttributedString(value[end..<range.lowerBound])
            // Isolate Hebrew direction without reversing letters or separating combining marks.
            let isolated = "\u{2067}\(value[range])\u{2069}"
            var hebrew = highlightVowels ? HebrewVowelHighlight.styled(isolated) : AttributedString(isolated)
            hebrew.font = hebrewFont
            result += hebrew
            end = range.upperBound
        }

        result += AttributedString(value[end...])
        return result
    }
}

private struct AnswerText: View {
    let value: String
    var inline = false

    var body: some View {
        if StudyMixedText.isStandaloneHebrew(value) {
            HebrewText(value: value, compact: inline, fillsWidth: false)
        } else if inline {
            StudyMixedText(value: value, relativeTo: .subheadline)
                .font(.subheadline.weight(.semibold))
        } else {
            StudyMixedText(value: value)
                .font(.body.weight(.medium))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct ResultsScreen: View {
    let chapter: Chapter
    let attempt: Attempt
    let retry: () -> Void
    let reviewMissed: () -> Void

    var body: some View {
        let ratio = attempt.questions.isEmpty ? 0 : Double(attempt.score) / Double(attempt.questions.count)
        StudyScroll(spacing: 16) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center) {
                    StudyCapsuleBadge(
                        text: chapter.label,
                        foreground: Color.white.opacity(0.92),
                        background: Color.white.opacity(0.18)
                    )
                    Spacer(minLength: 8)
                    Text(ratio, format: .percent.precision(.fractionLength(0)))
                        .font(.subheadline.bold().monospacedDigit())
                        .foregroundStyle(Color.white.opacity(0.92))
                }
                if let mode = attempt.alphabetMode {
                    Text(mode.title).font(.headline)
                    if let group = attempt.alphabetGroup, group != .all {
                        Text(group.title).font(.subheadline).foregroundStyle(Color.white.opacity(0.85))
                    }
                }
                if let title = attempt.vowelMode?.title ?? attempt.nounMode?.title {
                    Text(title).font(.headline)
                }
                Text("\(attempt.score) / \(attempt.questions.count)")
                    .font(.system(size: 40, weight: .bold).monospacedDigit())
                    .accessibilityIdentifier("result-score")
                Text("맞힌 문제 · 정답률 \(ratio, format: .percent.precision(.fractionLength(0)))")
                    .font(.subheadline)
                    .foregroundStyle(Color.white.opacity(0.90))
                StudyProgressBar(
                    value: Double(attempt.score),
                    total: Double(max(attempt.questions.count, 1)),
                    fill: .white,
                    track: Color.white.opacity(0.24),
                    height: 8
                )
            }
            .foregroundStyle(.white)
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [StudyColor.button, StudyColor.buttonLip],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 20)
            )
            .shadow(color: StudyColor.buttonLip.opacity(0.20), radius: 8, y: 4)

            if attempt.vowelMode == .wordPronunciation || attempt.nounMode != nil {
                missedReviewButton
            }

            Text("문항별 결과").sectionTitle().padding(.top, 4)
            ForEach(attempt.questions.indices, id: \.self) { index in
                let question = attempt.questions[index]
                let selection = attempt.answers[index]
                let wasCorrect = question.correct == selection
                VStack(alignment: .leading, spacing: 10) {
                    Label(wasCorrect ? "정답" : "오답",
                          systemImage: wasCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.caption.bold())
                        .foregroundStyle(wasCorrect ? StudyColor.accent : StudyColor.error)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(
                            wasCorrect ? StudyColor.leaf : StudyColor.errorSurface,
                            in: Capsule()
                        )
                    StudyMixedText(value: "\(index + 1). \(question.prompt)", relativeTo: .headline)
                        .font(.headline)
                        .foregroundStyle(StudyColor.ink)
                    if let hebrew = question.hebrew {
                        let vowelOffset = chapter.id == 2
                            ? Lesson.chapterTwoVowelOffset(prompt: question.prompt, hebrew: hebrew) : nil
                        HebrewText(value: hebrew, compact: true, fillsWidth: false,
                                   highlightVowels: attempt.vowelMode == .wordPronunciation,
                                   vowelOffset: vowelOffset, showsStandaloneEnding: attempt.nounMode == .ending)
                            .foregroundStyle(StudyColor.ink)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(StudyColor.canvas, in: RoundedRectangle(cornerRadius: 10))
                    }
                    HStack(alignment: .center, spacing: 10) {
                        Text("선택한 답")
                            .font(.caption.bold())
                            .foregroundStyle(StudyColor.muted)
                        AnswerText(value: question.options[selection], inline: true)
                            .foregroundStyle(wasCorrect ? StudyColor.accent : StudyColor.error)
                    }
                    if !wasCorrect {
                        HStack(alignment: .center, spacing: 10) {
                            Text("정답")
                                .font(.caption.bold())
                                .foregroundStyle(StudyColor.muted)
                            AnswerText(value: question.options[question.correct], inline: true)
                                .foregroundStyle(StudyColor.accent)
                        }
                    }
                    StudyMixedText(value: question.explanation, relativeTo: .subheadline)
                        .font(.subheadline)
                        .foregroundStyle(StudyColor.muted)
                }
                .studyCard(StudyColor.surface, border: wasCorrect ? StudyColor.line : StudyColor.error.opacity(0.3))
            }

            if attempt.vowelMode != .wordPronunciation && attempt.nounMode == nil {
                missedReviewButton
            }
            Button("다시 풀기", action: retry)
                .buttonStyle(RaisedAction())
                .accessibilityIdentifier("retry-practice")
        }
        .navigationTitle("문제 풀이 결과")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var missedReviewButton: some View {
        if attempt.hasMissedPracticeQuestions {
            Button("틀린 문제만 다시 풀기", action: reviewMissed)
                .buttonStyle(RaisedAction())
                .accessibilityIdentifier("review-missed")
        }
    }
}

enum StudyNotice: CaseIterable, Hashable {
    case ezra, tesseract, ocrDependencies

    var title: String {
        switch self {
        case .ezra: "Ezra SIL 라이선스"
        case .tesseract: "Tesseract 및 모델 라이선스"
        case .ocrDependencies: "사진 인식 구성 요소 고지"
        }
    }

    var resource: (folder: String, name: String) {
        switch self {
        case .ezra: ("Fonts", "EzraSIL-Licenses")
        case .tesseract: ("OCRResources", "Tesseract-Apache-2.0")
        case .ocrDependencies: ("OCRResources", "Third-Party-Notices")
        }
    }
}

struct StudySupportScreen: View {
    var body: some View {
        StudyScroll {
            VStack(alignment: .leading, spacing: 10) {
                Text("개인정보").sectionTitle()
                Text("선택하거나 촬영한 사진은 이 기기에서 단어 인식에 사용됩니다. 사진 가져오기 화면을 닫으면 앱은 사진을 보관하지 않습니다. 선택한 단어와 뜻, 학습·복습 기록은 기기에 저장됩니다.")
                Text("내 단어를 삭제하면 해당 단어와 복습 기록이 지워집니다. 앱을 삭제하면 이 기기에 보관된 앱 데이터도 삭제됩니다.")
            }
            .studyCard()

            VStack(alignment: .leading, spacing: 10) {
                Text("학습 자료").sectionTitle()
                Text("문법 설명, 학습용 한국어 뜻풀이, 연습 문제는 이 앱의 학습 흐름에 맞춰 작성했습니다. 성경 예문의 히브리어는 공개 도메인 웨스트민스터 레닌그라드 사본을 바탕으로 합니다.")
                Link("Westminster Leningrad Codex 권리 표기",
                     destination: URL(string: "https://github.com/openscriptures/morphhb/blob/master/LICENSE.md")!)
                Link("Gesenius 히브리어 문법 참고 문헌",
                     destination: URL(string: "https://en.wikisource.org/wiki/Gesenius%27_Hebrew_Grammar")!)
            }
            .studyCard()

            VStack(alignment: .leading, spacing: 10) {
                Text("글꼴 및 오픈소스").sectionTitle()
                ForEach(StudyNotice.allCases, id: \.self) { notice in
                    NavigationLink(notice.title, value: StudyRoute.notice(notice))
                }
            }
            .studyCard()
        }
        .navigationTitle("출처 및 개인정보")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct StudyNoticeScreen: View {
    let notice: StudyNotice

    var body: some View {
        let resource = notice.resource
        let text = Bundle.main.url(forResource: resource.name, withExtension: "txt",
                                   subdirectory: resource.folder).flatMap { try? String(contentsOf: $0, encoding: .utf8) }
        StudyScroll {
            Text(text ?? "라이선스 문서를 불러오지 못했습니다.")
                .font(.footnote.monospaced())
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle(notice.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
