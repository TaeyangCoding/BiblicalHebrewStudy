import SwiftUI
import UIKit

struct HomeScreen: View {
    let latestAttempts: [Chapter.ID: Attempt]

    private var nextChapter: Chapter? {
        Part.availableChapters.first { latestAttempts[$0.id] == nil }
    }

    var body: some View {
        StudyScroll {
            VStack(alignment: .leading, spacing: 10) {
                Text("성서 히브리어")
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                Text("문법 36장 · 현재 1–11장 학습 가능")
                    .font(.subheadline)
                    .foregroundStyle(StudyColor.accent)
            }

            VStack(alignment: .leading, spacing: 14) {
                Text("문법 주제 학습").sectionTitle()
                ProgressView(value: Double(latestAttempts.count), total: Double(Part.availableChapters.count))
                    .accessibilityLabel("학습한 장")
                    .accessibilityValue("\(latestAttempts.count)장 완료")
                Text("완료 \(latestAttempts.count) / \(Part.availableChapters.count)장")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if let nextChapter, !latestAttempts.isEmpty {
                    NavigationLink("이어서 학습 · \(nextChapter.id)장", value: StudyRoute.chapter(nextChapter.id))
                        .buttonStyle(RaisedAction())
                }
                NavigationLink("문법 주제 목록 보기", value: StudyRoute.catalog)
                    .buttonStyle(RaisedAction())
                    .accessibilityIdentifier("catalog-link")
            }
            .studyCard()

            ExampleCard(example: .openingVerse, home: true)

            NavigationLink(value: StudyRoute.vocabulary) {
                HStack(spacing: 12) {
                    Image(systemName: "character.book.closed")
                        .foregroundStyle(StudyColor.accent)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 5) {
                        Text("단어 학습").font(.headline)
                        Text("단어 목록 보기").font(.subheadline).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                }
                .studyCard()
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("vocabulary-link")

            NavigationLink(value: StudyRoute.history) {
                Label("학습 기록", systemImage: "clock.arrow.circlepath")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .studyCard()
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("history-link")
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct CatalogScreen: View {
    let latestAttempts: [Chapter.ID: Attempt]

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 14) {
                ForEach(Part.all) { part in
                    Text(part.label)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(StudyColor.accent)
                        .padding(.top, 14)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(part.chapters) { chapter in
                        NavigationLink(value: StudyRoute.chapter(chapter.id)) {
                            HStack(spacing: 12) {
                                Text(String(chapter.id))
                                    .font(.subheadline.bold().monospacedDigit())
                                    .frame(width: 36, height: 36)
                                    .foregroundStyle(StudyColor.accent)
                                    .background(StudyColor.leaf, in: RoundedRectangle(cornerRadius: 9))
                                    .accessibilityHidden(true)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(chapter.title).font(.headline)
                                    if let attempt = latestAttempts[chapter.id] {
                                        Text("최근 \(attempt.score) / \(attempt.questions.count) 정답")
                                            .font(.caption)
                                            .foregroundStyle(StudyColor.accent)
                                    } else if chapter.lesson == nil {
                                        Text("준비 중").font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                                Spacer(minLength: 6)
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                    .accessibilityHidden(true)
                            }
                            .studyCard()
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("chapter-\(chapter.id)")
                        .accessibilityLabel(chapter.label)
                    }
                }
            }
            .frame(maxWidth: 620)
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
            .frame(maxWidth: .infinity)
        }
        .background(StudyColor.canvas.ignoresSafeArea())
        .navigationTitle("문법 주제")
    }
}

struct ChapterScreen: View {
    let chapter: Chapter
    let part: Part?

    var body: some View {
        StudyScroll {
            VStack(alignment: .leading, spacing: 6) {
                if let part {
                    Text("제\(part.id)부 · \(chapter.id)장").font(.subheadline.bold()).foregroundStyle(StudyColor.accent)
                }
                Text(chapter.title).font(.largeTitle.bold()).accessibilityAddTraits(.isHeader)
            }

            if let lesson = chapter.lesson {
                VStack(alignment: .leading, spacing: 12) {
                    Text("문법 설명").sectionTitle()
                    ForEach(lesson.concepts, id: \.self) {
                        Text($0).fixedSize(horizontal: false, vertical: true)
                    }
                }
                .studyCard()

                VStack(alignment: .leading, spacing: 12) {
                    Text("예문과 형태 분석").sectionTitle()
                    ForEach(lesson.examples.indices, id: \.self) {
                        ExampleCard(example: lesson.examples[$0])
                    }
                }

                NavigationLink("연습 문제 풀기", value: StudyRoute.practice(chapter.id))
                    .buttonStyle(RaisedAction())
                    .accessibilityIdentifier("start-practice")

                VStack(alignment: .leading, spacing: 8) {
                    Text("학습 참고").font(.headline)
                    Link("『베이직 히브리어 문법』 제3판 \(chapter.id)장", destination: URL(string: "https://product.kyobobook.co.kr/detail/S000221581714")!)
                    Text("성경 예문은 웨스트민스터 레닌그라드 사본을 바탕으로 낭송 부호를 생략했습니다. 한국어 해석과 풀이는 학습용입니다.")
                        .foregroundStyle(.secondary)
                }
                .font(.footnote)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Label("준비 중인 주제입니다", systemImage: "book.closed")
                        .sectionTitle()
                        .accessibilityIdentifier("unavailable-title")
                    Text("현재 1장부터 11장까지 학습할 수 있습니다.")
                        .foregroundStyle(.secondary)
                }
                .studyCard()
            }
        }
        .navigationTitle("\(chapter.id)장")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct ExampleCard: View {
    let example: Lesson.Example
    var home = false
    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let source = example.source {
                Link(example.reference, destination: source)
                    .accessibilityHint("Sefaria에서 본문 열기")
                    .font(.subheadline.bold())
            } else {
                Text(example.reference).font(.subheadline.bold()).foregroundStyle(StudyColor.accent)
            }

            HebrewText(value: example.hebrew)
                .accessibilityIdentifier(home ? "verse" : "example-text")

            if !home {
                Text(example.meaning).font(.headline)
                Text(example.analysis).font(.subheadline)
            }

            Button {
                UIPasteboard.general.string = example.hebrew
                copied = true
                AccessibilityNotification.Announcement("히브리어를 복사했습니다").post()
            } label: {
                Label(copied ? "복사됨" : "히브리어 복사", systemImage: copied ? "checkmark" : "doc.on.doc")
                    .padding(.vertical, 5)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier(home ? "copy-home" : "copy-example")
        }
        .studyCard(StudyColor.leaf)
    }
}

struct PracticeScreen: View {
    let chapter: Chapter
    let lesson: Lesson
    let submit: (Attempt) -> Void
    @State private var questionIndex = 0
    @State private var selection: Int?
    @State private var answers: [Int] = []

    private var question: Lesson.Question { lesson.questions[questionIndex] }
    private var isLast: Bool { questionIndex == lesson.questions.count - 1 }

    var body: some View {
        StudyScroll {
            VStack(alignment: .leading, spacing: 8) {
                Text(chapter.label).font(.headline)
                ProgressView(value: Double(questionIndex + 1), total: Double(lesson.questions.count))
                    .accessibilityLabel("연습 진행")
                Text("문제 \(questionIndex + 1) / \(lesson.questions.count)")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(StudyColor.accent)
            }

            Text(question.prompt).sectionTitle()
            if let hebrew = question.hebrew {
                HebrewText(value: hebrew).studyCard(StudyColor.leaf)
            }

            VStack(spacing: 10) {
                ForEach(question.options.indices, id: \.self) { index in
                    Button {
                        selection = index
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: selection == index ? "largecircle.fill.circle" : "circle")
                                .foregroundStyle(StudyColor.accent)
                                .accessibilityHidden(true)
                            AnswerText(value: question.options[index])
                        }
                        .studyCard(selection == index ? StudyColor.leaf : StudyColor.surface)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selection == index ? .isSelected : [])
                    .accessibilityIdentifier("option-\(index)")
                }
            }
        }
        .id(questionIndex)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(isLast ? "결과 보기" : "다음 문제") {
                guard let selection else { return }
                let updated = answers + [selection]
                if isLast {
                    submit(Attempt(chapter: chapter.id, answers: updated, questions: lesson.questions))
                } else {
                    answers = updated
                    self.selection = nil
                    questionIndex += 1
                }
            }
            .buttonStyle(RaisedAction())
            .disabled(selection == nil)
            .accessibilityIdentifier("submit-answer")
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .background(StudyColor.canvas)
        }
        .navigationTitle("문법 연습")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct AnswerText: View {
    let value: String

    var body: some View {
        if value.unicodeScalars.contains(where: { (0x0590...0x05FF).contains($0.value) }),
           !value.unicodeScalars.contains(where: { (0xAC00...0xD7A3).contains($0.value) }) {
            HebrewText(value: value, compact: true)
        } else {
            Text(value).frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct ResultsScreen: View {
    let chapter: Chapter
    let attempt: Attempt
    let retry: () -> Void
    let showHistory: () -> Void

    var body: some View {
        StudyScroll {
            VStack(alignment: .leading, spacing: 8) {
                Text(chapter.label).font(.subheadline.bold())
                Text("\(attempt.score) / \(attempt.questions.count)")
                    .font(.largeTitle.bold().monospacedDigit())
                    .accessibilityIdentifier("result-score")
                Text("맞힌 문제 · 정답률 \(Double(attempt.score) / Double(attempt.questions.count), format: .percent.precision(.fractionLength(0)))")
                    .font(.subheadline)
            }
            .studyCard(StudyColor.leaf)

            Text("문항별 결과").sectionTitle()
            ForEach(attempt.questions.indices, id: \.self) { index in
                let question = attempt.questions[index]
                let selection = attempt.answers[index]
                let wasCorrect = question.correct == selection
                VStack(alignment: .leading, spacing: 8) {
                    Label(wasCorrect ? "정답" : "오답",
                          systemImage: wasCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.subheadline.bold())
                        .foregroundStyle(wasCorrect ? StudyColor.accent : StudyColor.error)
                    Text("\(index + 1). \(question.prompt)").font(.headline)
                    if let hebrew = question.hebrew {
                        HebrewText(value: hebrew, compact: true)
                    }
                    Text("선택한 답").font(.caption).foregroundStyle(.secondary)
                    AnswerText(value: question.options[selection])
                    if !wasCorrect {
                        Text("정답").font(.caption).foregroundStyle(.secondary)
                        AnswerText(value: question.options[question.correct])
                    }
                    Text(question.explanation).font(.subheadline).foregroundStyle(.secondary)
                }
                .studyCard()
            }

            Button("다시 풀기", action: retry)
                .buttonStyle(RaisedAction())
                .accessibilityIdentifier("retry-practice")
            Button("학습 기록 보기", action: showHistory)
                .buttonStyle(.bordered)
                .accessibilityIdentifier("history-link")
        }
        .navigationTitle("문제 풀이 결과")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct HistoryScreen: View {
    let attempts: [Attempt]

    var body: some View {
        StudyScroll {
            if attempts.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("아직 공부한 주제가 없습니다").sectionTitle()
                    NavigationLink("첫 주제 보기", value: StudyRoute.chapter(1))
                        .buttonStyle(RaisedAction())
                }
                .studyCard()
            } else {
                ForEach(attempts) { attempt in
                    if let chapter = Part.chapters.first(where: { $0.id == attempt.chapter }) {
                        NavigationLink(value: StudyRoute.results(attempt)) {
                            HStack(alignment: .firstTextBaseline) {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(chapter.label).font(.headline)
                                    Text(attempt.date.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text("\(attempt.score) / \(attempt.questions.count)")
                                    .font(.subheadline.bold().monospacedDigit())
                                    .foregroundStyle(StudyColor.accent)
                            }
                            .studyCard()
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("attempt-\(chapter.id)")
                    }
                }
            }
        }
        .navigationTitle("학습 기록")
    }
}
