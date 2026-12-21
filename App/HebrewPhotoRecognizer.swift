import CoreGraphics
import Foundation
import ImageIO
import Tesseract

struct VocabularyDraft: Identifiable, Hashable {
    let id: UUID
    var hebrew: String

    // A typed (or deliberately cleared) meaning overrides the OCR suggestion.
    // Until then, derive it from the current spelling, not the original OCR spelling.
    private var manualMeaning: String? = nil

    var meaning: String {
        get {
            if let manualMeaning { return manualMeaning }
            let spelling = hebrew.trimmingCharacters(in: .whitespacesAndNewlines)
                .precomposedStringWithCanonicalMapping
            guard let matches = Self.starterWordsBySpelling[spelling], matches.count == 1 else { return "" }
            return matches[0].meaning
        }
        set { manualMeaning = newValue }
    }

    init(id: UUID = UUID(), hebrew: String) {
        self.id = id
        self.hebrew = hebrew
    }

    private static let starterWordsBySpelling = Dictionary(grouping: VocabularyWord.starterWords, by: \.hebrew)
}

enum HebrewPhotoRecognizer {
    static func recognize(_ imageData: Data) async throws -> [VocabularyDraft] {
        let recognition = Task.detached(priority: .userInitiated) {
            try Task.checkCancellation()
            let text = try recognizedText(in: imageData)
            try Task.checkCancellation()
            return drafts(from: text)
        }
        return try await withTaskCancellationHandler {
            try await recognition.value
        } onCancel: {
            recognition.cancel()
        }
    }

    private static func recognizedText(in data: Data) throws -> String {
        let thumbnailOptions: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 3_000
        ]
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions as CFDictionary),
              let context = CGContext(
                data: nil, width: image.width, height: image.height, bitsPerComponent: 8,
                bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(),
                bitmapInfo: CGImageAlphaInfo.none.rawValue
              ),
              let pixels = context.data else {
            throw RecognitionError.invalidImage
        }

        let bounds = CGRect(x: 0, y: 0, width: image.width, height: image.height)
        context.setFillColor(gray: 1, alpha: 1)
        context.fill(bounds)
        context.draw(image, in: bounds)

        guard let model = Bundle.main.url(forResource: "heb", withExtension: "traineddata", subdirectory: "OCRResources"),
              let engine = TessBaseAPICreate() else {
            throw RecognitionError.unavailable
        }
        defer { TessBaseAPIDelete(engine) }

        let modelPath = model.deletingLastPathComponent().path
        guard TessBaseAPIInit2(engine, modelPath, "heb", OEM_LSTM_ONLY) == 0 else {
            throw RecognitionError.unavailable
        }

        try Task.checkCancellation()
        TessBaseAPISetPageSegMode(engine, PSM_SPARSE_TEXT)
        TessBaseAPISetImage(engine, pixels.assumingMemoryBound(to: UInt8.self),
                           Int32(image.width), Int32(image.height), 1, Int32(context.bytesPerRow))
        TessBaseAPISetSourceResolution(engine, 300)
        guard let contents = TessBaseAPIGetUTF8Text(engine) else {
            throw RecognitionError.failed
        }
        defer { TessDeleteText(contents) }
        withExtendedLifetime(context) {}
        return String(cString: contents)
    }

    private static func drafts(from text: String) -> [VocabularyDraft] {
        let normalized = text.precomposedStringWithCompatibilityMapping
        let separators = CharacterSet(charactersIn: "א"..."ת")
        let marks = CharacterSet(charactersIn: "\u{0591}"..."\u{05BD}")
            .union(CharacterSet(charactersIn: "\u{05BF}\u{05C1}\u{05C2}\u{05C4}\u{05C5}\u{05C7}"))
        let candidates = normalized.components(separatedBy: separators.union(marks).inverted)
        var seen = Set<String>()
        return candidates.compactMap { candidate in
            let spelling = String(candidate.unicodeScalars.drop(while: { marks.contains($0) })).precomposedStringWithCanonicalMapping
            guard !spelling.isEmpty, seen.insert(spelling).inserted else { return nil }
            return VocabularyDraft(hebrew: spelling)
        }
    }

    private enum RecognitionError: LocalizedError {
        case invalidImage
        case unavailable
        case failed

        var errorDescription: String? {
            switch self {
            case .invalidImage: "사진을 열 수 없습니다. 다른 사진을 선택해 주세요."
            case .unavailable: "사진 인식을 준비하지 못했습니다. 앱을 다시 열어 주세요."
            case .failed: "사진을 읽지 못했습니다. 히브리어가 선명한 사진으로 다시 시도해 주세요."
            }
        }
    }
}
