import CoreText
import SwiftUI
import UIKit

@main
struct BiblicalHebrewStudyApp: App {
    init() {
        _ = StudyTypography.hebrewFont
    }

    var body: some Scene {
        WindowGroup {
            #if DEBUG
            if let suite = ProcessInfo.processInfo.environment["STUDY_TEST_DEFAULTS"],
               let defaults = UserDefaults(suiteName: suite) {
                StudyView().defaultAppStorage(defaults)
            } else {
                StudyView()
            }
            #else
            StudyView()
            #endif
        }
    }
}

enum StudyTypography {
    static let hebrewFont: String? = {
        guard let url = Bundle.main.url(forResource: "SILEOT", withExtension: "ttf", subdirectory: "Fonts") else {
            return nil
        }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        return UIFont(name: "EzraSIL", size: 38)?.fontName
    }()
}

enum StudyRoute: Hashable {
    case chapter(Chapter.ID)
    case practice(Chapter.ID)
    case chapterGrammar(Chapter.ID)
    case chapterLearning(Chapter.ID)
    case irregularNouns
    case alphabetLearning
    case alphabetQuiz(AlphabetQuizMode, AlphabetGroup)
    case practiceReview(Attempt)
    case alphabetRecall(AlphabetGroup)
    case alphabetWriting(AlphabetGroup)
    case vowelQuiz(VowelQuizMode)
    case nounQuiz(NounQuizMode)
    case vowelRecall
    case vowelWriting
    case results(Attempt)
    case history
    case support
    case notice(StudyNotice)
}

private enum StudyTab: Hashable {
    case home, grammar, vocabulary
}

struct StudyView: View {
    @AppStorage("grammarAttemptsV1") private var storedAttempts = Data()
    @State private var tab: StudyTab = .home
    @State private var homePath: [StudyRoute] = []
    @State private var grammarPath: [StudyRoute] = []
    @State private var historySaveFailed = false

    private var attempts: [Attempt] {
        (try? Attempt.history(from: storedAttempts)) ?? []
    }

    private var latestAttempts: [Chapter.ID: Attempt] {
        Dictionary(attempts.map { ($0.chapter, $0) }, uniquingKeysWith: { newest, _ in newest })
    }

    var body: some View {
        TabView(selection: $tab) {
            stack(path: $homePath) {
                HomeScreen(
                    latestAttempts: latestAttempts,
                    showCatalog: showCatalog
                )
            }
            .tabItem { Label("홈", systemImage: "house") }
            .tag(StudyTab.home)

            stack(path: $grammarPath) {
                CatalogScreen(latestAttempts: latestAttempts)
            }
            .tabItem { Label("문법", systemImage: "book") }
            .tag(StudyTab.grammar)

            NavigationStack {
                VocabularyScreen()
            }
            .tabItem { Label("단어", systemImage: "bookmark") }
            .tag(StudyTab.vocabulary)

        }
        .tint(StudyColor.accent)
        .foregroundStyle(StudyColor.ink)
        .alert("학습 기록을 저장하지 못했습니다.", isPresented: $historySaveFailed) {
            Button("확인", role: .cancel) {}
        } message: {
            Text("이번 결과는 볼 수 있습니다. 이전 기록은 보존했습니다.")
        }
    }

    private func stack<Content: View>(
        path: Binding<[StudyRoute]>,
        @ViewBuilder content: () -> Content
    ) -> some View {
        NavigationStack(path: path) {
            content()
                .navigationDestination(for: StudyRoute.self) { route in
                    destination(route, path: path)
                        .toolbar(.hidden, for: .tabBar)
                }
        }
    }

    @ViewBuilder
    private func destination(_ route: StudyRoute, path: Binding<[StudyRoute]>) -> some View {
        switch route {
        case .chapter(let id):
            if let chapter = chapter(id) {
                ChapterScreen(
                    chapter: chapter,
                    part: Part.all.first { $0.chapters.contains(where: { $0.id == id }) },
                    showCatalog: showCatalog
                )
            }
        case .practice(let id):
            if let chapter = chapter(id), let lesson = chapter.lesson {
                PracticeScreen(chapter: chapter, questions: lesson.questions) { save($0, path: path) }
            }
        case .chapterGrammar(let id):
            if let chapter = chapter(id), let lesson = chapter.lesson {
                ChapterGrammarScreen(chapter: chapter, lesson: lesson)
            }
        case .chapterLearning(let id):
            if let chapter = chapter(id), let lesson = chapter.lesson {
                ChapterLearningScreen(chapter: chapter, lesson: lesson)
            }
        case .irregularNouns:
            IrregularNounScreen()
        case .alphabetLearning:
            AlphabetLearningScreen()
        case .alphabetQuiz(let mode, let group):
            if let chapter = chapter(1) {
                AlphabetQuizScreen(chapter: chapter, mode: mode, group: group) { save($0, path: path) }
            }
        case .practiceReview(let attempt):
            if let chapter = chapter(attempt.chapter), attempt.hasMissedPracticeQuestions {
                if let mode = attempt.alphabetMode {
                    AlphabetQuizScreen(chapter: chapter, mode: mode, group: attempt.alphabetGroup ?? .all,
                                       review: attempt) { save($0, path: path) }
                } else if let mode = attempt.vowelMode {
                    VowelQuizScreen(chapter: chapter, mode: mode, review: attempt) { save($0, path: path) }
                } else if let mode = attempt.nounMode {
                    NounQuizScreen(chapter: chapter, mode: mode, review: attempt) { save($0, path: path) }
                }
            }
        case .alphabetRecall(let group):
            AlphabetRecallScreen(group: group)
        case .alphabetWriting(let group):
            HandwritingScreen(items: group.practiceLetters.map { .init(name: $0.name, glyph: $0.glyph) })
        case .vowelQuiz(let mode):
            if let chapter = chapter(2) {
                VowelQuizScreen(chapter: chapter, mode: mode) { save($0, path: path) }
            }
        case .nounQuiz(let mode):
            if let chapter = chapter(4) {
                NounQuizScreen(chapter: chapter, mode: mode) { save($0, path: path) }
            }
        case .vowelRecall:
            VowelRecallScreen()
        case .vowelWriting:
            HandwritingScreen(items: HebrewVowel.all.map { .init(name: $0.name, glyph: $0.example, vowelOffset: $0.exampleVowelOffset) }, isVowel: true)
        case .results(let attempt):
            if let chapter = chapter(attempt.chapter) {
                ResultsScreen(chapter: chapter, attempt: attempt, retry: {
                    path.wrappedValue = Array(path.wrappedValue.dropLast()) + [practiceRoute(for: attempt)]
                }, reviewMissed: {
                    path.wrappedValue = Array(path.wrappedValue.dropLast()) + [.practiceReview(attempt)]
                })
            }
        case .history:
            GrammarHistoryScreen(storedAttempts: $storedAttempts)
        case .support:
            StudySupportScreen()
        case .notice(let notice):
            StudyNoticeScreen(notice: notice)
        }
    }

    private func showCatalog() {
        grammarPath.removeAll()
        if tab == .home { homePath.removeAll() }
        tab = .grammar
    }

    private func chapter(_ id: Int) -> Chapter? {
        Part.chapters.first { $0.id == id }
    }

    private func save(_ attempt: Attempt, path: Binding<[StudyRoute]>) {
        let currentRoute = path.wrappedValue.last
        let isReview: Bool
        if case .practiceReview(let previous) = currentRoute {
            isReview = practiceRoute(for: previous) == practiceRoute(for: attempt)
        } else {
            isReview = false
        }
        guard currentRoute == practiceRoute(for: attempt) || isReview else { return }
        do {
            let previous = try Attempt.history(from: storedAttempts)
            storedAttempts = try JSONEncoder().encode([attempt] + previous)
        } catch {
            historySaveFailed = true
        }
        path.wrappedValue = Array(path.wrappedValue.dropLast()) + [.results(attempt)]
    }

    private func practiceRoute(for attempt: Attempt) -> StudyRoute {
        if let mode = attempt.alphabetMode {
            return .alphabetQuiz(mode, attempt.alphabetGroup ?? .all)
        }
        if let mode = attempt.vowelMode { return .vowelQuiz(mode) }
        if let mode = attempt.nounMode { return .nounQuiz(mode) }
        return .practice(attempt.chapter)
    }
}

enum StudyColor {
    static let ink = Color(light: 0x1F2D27, dark: 0xECF0E8)
    static let muted = Color(light: 0x57665F, dark: 0xA4B3AA)
    static let accent = Color(light: 0x225B44, dark: 0x9ED9B3)
    static let canvas = Color(light: 0xF7F4EB, dark: 0x141D19)
    static let surface = Color(light: 0xFFFDF8, dark: 0x1F2C26)
    static let surfaceSecondary = Color(light: 0xF1EDE2, dark: 0x26352E)
    static let leaf = Color(light: 0xE5EFE1, dark: 0x283E32)
    static let line = Color(light: 0xE2DFCF, dark: 0x35463E)
    static let button = Color(light: 0x285F47, dark: 0x326A4E)
    static let buttonLip = Color(light: 0x194331, dark: 0x1B3E2C)
    static let error = Color(light: 0x923C32, dark: 0xF3A89E)
    static let errorSurface = Color(light: 0xFBF0EE, dark: 0x382220)
    static let warmAccent = Color(light: 0x8A6A2F, dark: 0xD8BC7E)
    static let warmTint = Color(light: 0xF3ECE0, dark: 0x2A2920)
}

enum StudyMetrics {
    static let cardRadius: CGFloat = 18
    static let controlRadius: CGFloat = 14
    static let smallRadius: CGFloat = 10
    static let sectionSpacing: CGFloat = 20
    static let itemSpacing: CGFloat = 10
    static let cardPadding: CGFloat = 16
}

private extension Color {
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 255) / 255,
                           green: CGFloat((hex >> 8) & 255) / 255,
                           blue: CGFloat(hex & 255) / 255, alpha: 1)
        })
    }
}

struct StudyScroll<Content: View>: View {
    var background: Color = StudyColor.canvas
    var horizontalPadding: CGFloat = 20
    var spacing: CGFloat = StudyMetrics.sectionSpacing
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: spacing) {
                content
            }
            .frame(maxWidth: 640)
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, 18)
            .frame(maxWidth: .infinity)
        }
        .background(background.ignoresSafeArea())
    }
}

struct HebrewText: View {
    let value: String
    var compact = false
    var centered = false
    var fillsWidth = true
    var highlightVowels = false
    var vowelOffset: Int?
    var endingStart: Int?
    var showsStandaloneEnding = false
    @ScaledMetric(relativeTo: .title) private var size = 37.0

    var body: some View {
        let pointSize = centered ? size * 1.45 : compact ? size * 0.74 : size
        let base = text
            .font(StudyTypography.hebrewFont.map { .custom($0, fixedSize: pointSize) } ?? .system(size: pointSize))
            .lineSpacing(7)
            .padding(.vertical, 3)
            .multilineTextAlignment(centered ? .center : .leading)
            .environment(\.layoutDirection, .rightToLeft)

        if fillsWidth {
            base.frame(maxWidth: .infinity, alignment: centered ? .center : .leading)
        } else {
            base
        }
    }

    private var text: Text {
        if showsStandaloneEnding, let first = value.unicodeScalars.first, (0x05B0...0x05BB).contains(first.value) {
            // Shape the initial mark against an invisible base. The original ending stays unchanged.
            var styled = AttributedString("א" + value)
            let scalars = styled.unicodeScalars
            let afterBase = scalars.index(after: scalars.startIndex)
            styled[scalars.startIndex..<afterBase].foregroundColor = .clear
            return Text(styled).accessibilityLabel(Text(value))
        }
        if let endingStart {
            var styled = AttributedString(value)
            let indices = Array(styled.unicodeScalars.indices) + [styled.endIndex]
            let scalars = Array(value.unicodeScalars)
            let ending = scalars[endingStart...]
            let firstLetter = ending.firstIndex { (0x05D0...0x05EA).contains($0.value) } ?? scalars.endIndex
            for offset in ending.indices {
                if offset >= firstLetter || !NounEndingExample.isConsonantPoint(scalars[offset]) {
                    styled[indices[offset]..<indices[offset + 1]].foregroundColor = StudyColor.error
                }
            }
            return Text(styled).accessibilityLabel(Text(value))
        }
        if highlightVowels || vowelOffset != nil {
            return Text(HebrewVowelHighlight.styled(value, vowelOffset: vowelOffset)).accessibilityLabel(Text(value))
        }
        return Text(value)
    }
}

enum HebrewVowelHighlight {
    // In chapter 2 these standalone forms and words explicitly teach shureq.
    // A middle dot on vav may also be dagesh elsewhere.
    private static let shureqExamples: Set<String> = ["וּ", "אוּ", "סוּר", "רוּחַ"]

    static func styled(_ value: String, vowelOffset: Int? = nil) -> AttributedString {
        let scalars = Array(value.unicodeScalars)
        var display = String.UnicodeScalarView()
        var coloredOffsets: [Int] = []
        var displayOffset = 0
        for (offset, scalar) in scalars.enumerated() {
            let shouldHighlight = vowelOffset.map { $0 == offset } ?? true
            let shureq = scalar.value == 0x05BC && isShureq(in: scalars, at: offset)
            let holamOnVav = scalar.value == 0x05B9 && offset > 0 && scalars[offset - 1].value == 0x05D5
            if shouldHighlight && (shureq || holamOnVav) {
                // Ezra SIL precomposes these two vav glyphs. Keep the dot separate in the
                // display string so it can carry its own color while staying attached.
                display.append("\u{200C}")
                displayOffset += 1
            }
            if shouldHighlight && (shureq || (0x05B0...0x05BB).contains(scalar.value) || scalar.value == 0x05C7) {
                coloredOffsets.append(displayOffset)
            }
            display.append(scalar)
            displayOffset += 1
        }

        var text = AttributedString(String(display))
        let indices = Array(text.unicodeScalars.indices) + [text.endIndex]
        for offset in coloredOffsets {
            text[indices[offset]..<indices[offset + 1]].foregroundColor = StudyColor.error
        }
        return text
    }

    private static func isShureq(in scalars: [Unicode.Scalar], at offset: Int) -> Bool {
        guard offset > 0, scalars[offset - 1].value == 0x05D5 else { return false }
        let start = scalars[..<offset].lastIndex { !(0x0590...0x05F2).contains($0.value) }
        let end = scalars[(offset + 1)...].firstIndex { !(0x0590...0x05F2).contains($0.value) }
        let word = scalars[(start.map { $0 + 1 } ?? 0)..<(end ?? scalars.count)]
        return shureqExamples.contains(String(String.UnicodeScalarView(word)))
    }
}

struct PrimaryActionLabel: View {
    let title: String
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Text(title)
            .foregroundStyle(isEnabled ? Color.white : Color.secondary)
            .frame(maxWidth: .infinity, minHeight: 30)
    }
}

struct RaisedAction: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundStyle(enabled ? Color.white : StudyColor.muted)
            .background(
                enabled ? StudyColor.button : StudyColor.surfaceSecondary,
                in: RoundedRectangle(cornerRadius: StudyMetrics.controlRadius)
            )
            .offset(y: configuration.isPressed && !reduceMotion ? 2 : 0)
            .padding(.bottom, 3)
            .background(
                enabled ? StudyColor.buttonLip : StudyColor.line,
                in: RoundedRectangle(cornerRadius: StudyMetrics.controlRadius)
            )
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct StudyOptionButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.99 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct StudyProgressBar: View {
    let value: Double
    let total: Double
    var fill: Color = StudyColor.accent
    var track: Color = StudyColor.line.opacity(0.75)
    var height: CGFloat = 7

    private var ratio: Double {
        guard total > 0 else { return 0 }
        return min(max(value / total, 0), 1)
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule().fill(track)
                Capsule()
                    .fill(fill)
                    .frame(width: max(ratio > 0 ? height : 0, geometry.size.width * ratio))
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

struct StudyCapsuleBadge: View {
    let text: String
    var foreground: Color = StudyColor.accent
    var background: Color = StudyColor.leaf

    var body: some View {
        Text(text)
            .font(.caption.bold().monospacedDigit())
            .foregroundStyle(foreground)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(background, in: Capsule())
    }
}

extension View {
    func studyCard(
        _ color: Color = StudyColor.surface,
        border: Color = StudyColor.line,
        borderWidth: CGFloat = 1,
        radius: CGFloat = StudyMetrics.cardRadius,
        padding: CGFloat = StudyMetrics.cardPadding
    ) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(color, in: RoundedRectangle(cornerRadius: radius))
            .overlay {
                RoundedRectangle(cornerRadius: radius)
                    .strokeBorder(border, lineWidth: borderWidth)
                    .allowsHitTesting(false)
            }
            .shadow(color: Color.black.opacity(0.03), radius: 3, y: 1)
    }

    func sectionTitle() -> some View {
        self.font(.title3.bold())
            .foregroundStyle(StudyColor.ink)
            .accessibilityAddTraits(.isHeader)
    }
}
