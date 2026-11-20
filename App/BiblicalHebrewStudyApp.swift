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
    case catalog
    case chapter(Chapter.ID)
    case practice(Chapter.ID)
    case results(Attempt)
    case vocabulary
    case history
}

struct StudyView: View {
    @AppStorage("grammarAttemptsV1") private var storedAttempts = Data()
    @State private var path: [StudyRoute] = []

    private var attempts: [Attempt] {
        (try? JSONDecoder().decode([Attempt].self, from: storedAttempts)) ?? []
    }

    private var latestAttempts: [Chapter.ID: Attempt] {
        Dictionary(attempts.map { ($0.chapter, $0) }, uniquingKeysWith: { newest, _ in newest })
    }

    var body: some View {
        NavigationStack(path: $path) {
            HomeScreen(latestAttempts: latestAttempts)
                .navigationDestination(for: StudyRoute.self) { route in
                    switch route {
                    case .catalog:
                        CatalogScreen(latestAttempts: latestAttempts)
                    case .chapter(let id):
                        if let chapter = chapter(id) {
                            ChapterScreen(chapter: chapter, part: Part.all.first { $0.chapters.contains(where: { $0.id == id }) })
                        }
                    case .practice(let id):
                        if let chapter = chapter(id), let lesson = chapter.lesson {
                            PracticeScreen(chapter: chapter, lesson: lesson, submit: save)
                        }
                    case .results(let attempt):
                        if let chapter = chapter(attempt.chapter) {
                            ResultsScreen(chapter: chapter, attempt: attempt, retry: {
                                path[path.count - 1] = .practice(chapter.id)
                            }, showHistory: {
                                path = [.history]
                            })
                        }
                    case .vocabulary:
                        VocabularyScreen()
                    case .history:
                        HistoryScreen(attempts: attempts)
                    }
                }
        }
        .tint(StudyColor.accent)
        .foregroundStyle(StudyColor.ink)
    }

    private func chapter(_ id: Int) -> Chapter? {
        Part.chapters.first { $0.id == id }
    }

    private func save(_ attempt: Attempt) {
        guard path.last == .practice(attempt.chapter),
              let encoded = try? JSONEncoder().encode([attempt] + attempts) else { return }
        storedAttempts = encoded
        path[path.count - 1] = .results(attempt)
    }
}

enum StudyColor {
    static let ink = Color(light: 0x202F2A, dark: 0xECF0E8)
    static let accent = Color(light: 0x235B45, dark: 0xA9DDBA)
    static let canvas = Color(light: 0xF7F5EC, dark: 0x151F1B)
    static let surface = Color(light: 0xFFFDF7, dark: 0x23312A)
    static let leaf = Color(light: 0xE4EFE0, dark: 0x2D4235)
    static let line = Color(light: 0xE3E2D3, dark: 0x405047)
    static let button = Color(light: 0x2F674D, dark: 0x356D50)
    static let buttonLip = Color(light: 0x194733, dark: 0x1A3728)
    static let error = Color(light: 0x923C32, dark: 0xF3A89E)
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
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                content
            }
            .frame(maxWidth: 620)
            .padding(20)
            .frame(maxWidth: .infinity)
        }
        .background(StudyColor.canvas.ignoresSafeArea())
    }
}

struct HebrewText: View {
    let value: String
    var compact = false
    @ScaledMetric(relativeTo: .title) private var size = 37.0

    var body: some View {
        let pointSize = compact ? size * 0.7 : size
        Text(value)
            .font(StudyTypography.hebrewFont.map { .custom($0, fixedSize: pointSize) } ?? .system(size: pointSize))
            .lineSpacing(7)
            .padding(.vertical, 3)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .environment(\.layoutDirection, .rightToLeft)
    }
}

struct RaisedAction: ButtonStyle {
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundStyle(enabled ? Color.white : StudyColor.ink.opacity(0.65))
            .background(enabled ? StudyColor.button : StudyColor.line, in: RoundedRectangle(cornerRadius: 14))
            .offset(y: configuration.isPressed ? 3 : 0)
            .padding(.bottom, 4)
            .background(enabled ? StudyColor.buttonLip : StudyColor.line, in: RoundedRectangle(cornerRadius: 14))
    }
}

extension View {
    func studyCard(_ color: Color = StudyColor.surface) -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(color, in: RoundedRectangle(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(StudyColor.line, lineWidth: 1)
                    .allowsHitTesting(false)
            }
    }

    func sectionTitle() -> some View {
        self.font(.title2.bold()).accessibilityAddTraits(.isHeader)
    }
}
