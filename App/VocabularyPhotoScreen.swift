import AVFoundation
import ImageIO
import PhotosUI
import SwiftUI
import UIKit

struct VocabularyPhotoScreen: View {
    let onAdd: ([VocabularyDraft]) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var photo: PhotosPickerItem?
    @State private var showCamera = false
    @State private var showCameraAccessMessage = false
    @State private var phase = ImportPhase.choose
    @State private var preview: UIImage?
    @State private var drafts: [VocabularyDraft] = []
    @State private var selectedIDs: Set<UUID> = []
    @State private var filter = DraftFilter.all
    @State private var recognitionTask: Task<Void, Never>?
    @State private var cameraAccessTask: Task<Void, Never>?
    @FocusState private var draftFocus: DraftField?

    private var cameraAvailable: Bool {
        UIImagePickerController.isSourceTypeAvailable(.camera)
    }

    private var selectedDrafts: [VocabularyDraft] {
        drafts.filter { selectedIDs.contains($0.id) }
    }

    private var canAdd: Bool {
        !selectedDrafts.isEmpty && selectedDrafts.allSatisfy { draft in
            PersonalVocabulary.isValidHebrew(draft.hebrew)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                switch phase {
                case .choose:
                    choosePhoto
                case .recognizing:
                    recognizing
                case .failed(let message):
                    failed(message)
                case .review:
                    review
                }
            }
            .navigationTitle(phase.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("닫기") {
                        cancelTasks()
                        dismiss()
                    }
                    .accessibilityIdentifier("photo-close")
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("완료") { draftFocus = nil }
                        .accessibilityIdentifier("photo-keyboard-done")
                }
            }
        }
        .tint(StudyColor.accent)
        .foregroundStyle(StudyColor.ink)
        .onChange(of: photo) { _, item in
            guard let item else { return }
            recognize {
                try await item.loadTransferable(type: Data.self)
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            VocabularyCamera { data in
                showCamera = false
                if let data {
                    recognize { data }
                }
            }
            .ignoresSafeArea()
        }
        .alert("카메라를 사용할 수 없습니다", isPresented: $showCameraAccessMessage) {
            Button("확인", role: .cancel) {}
        } message: {
            Text("설정에서 카메라 접근을 허용하거나 사진첩에서 사진을 선택해 주세요.")
        }
        .onDisappear(perform: cancelTasks)
    }

    private var choosePhoto: some View {
        StudyScroll {
            VStack(alignment: .leading, spacing: 14) {
                Text("사진에서 히브리어 단어 찾기")
                    .sectionTitle()
                Text("글자가 선명하게 보이는 학습 자료 사진을 선택하세요.")
                    .foregroundStyle(.secondary)
                Image(systemName: "text.viewfinder")
                    .font(.system(size: 62, weight: .light))
                    .foregroundStyle(StudyColor.accent)
                    .frame(maxWidth: .infinity, minHeight: 137)
                    .accessibilityHidden(true)
            }
            .studyCard(StudyColor.leaf)

            PhotosPicker(selection: $photo, matching: .images) {
                Label("사진첩에서 선택", systemImage: "photo.on.rectangle")
            }
            .buttonStyle(RaisedAction())
            .accessibilityIdentifier("photo-library-picker")

            if cameraAvailable {
                Button(action: requestCamera) {
                    Label("사진 찍기", systemImage: "camera")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("photo-camera")
            }
        }
    }

    private var recognizing: some View {
        StudyScroll {
            VStack(alignment: .leading, spacing: 14) {
                ProgressView()
                    .accessibilityHidden(true)
                Text("사진에서 단어를 추출하는 중")
                    .sectionTitle()
                    .accessibilityIdentifier("photo-recognizing")
                Text("사진 속 히브리어를 기기에서 읽고 있습니다.")
                    .foregroundStyle(.secondary)
            }
            .studyCard(StudyColor.leaf)
        }
    }

    private func failed(_ message: String) -> some View {
        StudyScroll {
            VStack(alignment: .leading, spacing: 14) {
                Label("단어를 추출하지 못했습니다", systemImage: "exclamationmark.circle")
                    .sectionTitle()
                    .accessibilityIdentifier("photo-failure")
                Text(message)
                    .foregroundStyle(.secondary)
                if let preview {
                    photoPreview(preview)
                }
            }
            .studyCard()

            Button("다른 사진 선택", action: reset)
                .buttonStyle(RaisedAction())
                .accessibilityIdentifier("photo-retry")
        }
    }

    private var review: some View {
        StudyScroll {
            VStack(alignment: .leading, spacing: 10) {
                Text("추출된 단어 확인")
                    .sectionTitle()
                    .accessibilityIdentifier("photo-review")
                Text("추가할 단어를 고르고 철자나 뜻을 확인하세요.")
                    .foregroundStyle(.secondary)
            }

            if let preview {
                photoPreview(preview)
            }

            filterPicker

            let visibleIndices = drafts.indices.filter { index in
                let selected = selectedIDs.contains(drafts[index].id)
                return filter == .all || (filter == .selected && selected) || (filter == .unselected && !selected)
            }
            if visibleIndices.isEmpty {
                Text(filter == .selected ? "선택한 단어가 없습니다." : "선택하지 않은 단어가 없습니다.")
                    .foregroundStyle(.secondary)
                    .studyCard()
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(visibleIndices, id: \.self) { index in
                        draftCard($drafts[index], number: index + 1)
                    }
                }
            }

            Button("다른 사진 선택", action: reset)
                .buttonStyle(.bordered)
                .accessibilityIdentifier("photo-retry")
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 8) {
                Text("\(selectedIDs.count)개 단어 선택됨")
                    .font(.subheadline.bold())
                    .accessibilityIdentifier("photo-selection-count")
                if !selectedIDs.isEmpty && !canAdd {
                    Text("선택한 항목의 히브리어 철자를 확인하세요.")
                        .font(.footnote)
                        .foregroundStyle(StudyColor.error)
                }
                Button("내 단어 목록에 추가") {
                    guard canAdd else { return }
                    onAdd(selectedDrafts)
                    dismiss()
                }
                .buttonStyle(RaisedAction())
                .disabled(!canAdd)
                .accessibilityIdentifier("photo-add-selected")
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(StudyColor.canvas)
        }
    }

    private var filterPicker: some View {
        HStack(spacing: 6) {
            ForEach(DraftFilter.allCases) { item in
                Button(item.label) { filter = item }
                    .font(.subheadline.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .foregroundStyle(filter == item ? StudyColor.accent : StudyColor.ink)
                    .background(
                        filter == item ? StudyColor.leaf : StudyColor.surface,
                        in: RoundedRectangle(cornerRadius: 10)
                    )
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(filter == item ? .isSelected : [])
                    .accessibilityIdentifier("photo-filter-\(item.rawValue)")
            }
        }
        .padding(4)
        .background(StudyColor.line, in: RoundedRectangle(cornerRadius: 14))
    }

    private func draftCard(_ draft: Binding<VocabularyDraft>, number: Int) -> some View {
        let id = draft.wrappedValue.id
        let isSelected = selectedIDs.contains(id)
        let hebrewFont = StudyTypography.hebrewFont.map { Font.custom($0, size: 30, relativeTo: .title2) } ?? .title2
        return HStack(alignment: .top, spacing: 8) {
            Button {
                if isSelected {
                    selectedIDs.remove(id)
                } else {
                    selectedIDs.insert(id)
                }
            } label: {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(StudyColor.accent)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isSelected ? "\(number)번 단어 선택 해제" : "\(number)번 단어 선택")
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            .accessibilityIdentifier("photo-candidate-\(number)")

            VStack(spacing: 10) {
                TextField("히브리어", text: draft.hebrew)
                    .font(hebrewFont)
                    .multilineTextAlignment(.leading)
                    .environment(\.layoutDirection, .rightToLeft)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)
                    .focused($draftFocus, equals: .hebrew(id))
                    .accessibilityIdentifier("photo-draft-hebrew-\(number)")
                TextField("뜻 입력(선택)", text: draft.meaning)
                    .textFieldStyle(.roundedBorder)
                    .focused($draftFocus, equals: .meaning(id))
                    .accessibilityIdentifier("photo-draft-meaning-\(number)")
            }
        }
        .studyCard(isSelected ? StudyColor.leaf : StudyColor.surface)
    }

    private func photoPreview(_ image: UIImage) -> some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity, maxHeight: 144)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .accessibilityLabel("선택한 사진")
    }

    private func recognize(loadData: @escaping () async throws -> Data?) {
        recognitionTask?.cancel()
        phase = .recognizing
        preview = nil
        drafts = []
        selectedIDs = []
        filter = .all

        recognitionTask = Task { @MainActor in
            do {
                guard let data = try await loadData() else {
                    try Task.checkCancellation()
                    phase = .failed("사진을 읽을 수 없습니다. 다른 사진을 선택해 주세요.")
                    return
                }
                try Task.checkCancellation()
                preview = thumbnail(from: data)
                let candidates = try await HebrewPhotoRecognizer.recognize(data)
                try Task.checkCancellation()
                guard !candidates.isEmpty else {
                    phase = .failed("히브리어가 감지되지 않았습니다. 글자가 선명한 사진을 선택해 주세요.")
                    return
                }
                drafts = candidates
                selectedIDs = Set(candidates.map(\.id))
                phase = .review
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled else { return }
                phase = .failed("사진을 처리할 수 없습니다. 글자가 선명한 다른 사진을 선택해 주세요.")
            }
        }
    }

    private func reset() {
        draftFocus = nil
        cancelTasks()
        photo = nil
        preview = nil
        drafts = []
        selectedIDs = []
        filter = .all
        phase = .choose
    }

    private func requestCamera() {
        guard cameraAvailable else { return }
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            showCamera = true
        case .notDetermined:
            cameraAccessTask?.cancel()
            cameraAccessTask = Task { @MainActor in
                let granted = await AVCaptureDevice.requestAccess(for: .video)
                guard !Task.isCancelled else { return }
                showCamera = granted
                showCameraAccessMessage = !granted
            }
        default:
            showCameraAccessMessage = true
        }
    }

    private func cancelTasks() {
        recognitionTask?.cancel()
        recognitionTask = nil
        cameraAccessTask?.cancel()
        cameraAccessTask = nil
    }

    private func thumbnail(from data: Data) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: 600
              ] as CFDictionary) else { return nil }
        return UIImage(cgImage: thumbnail)
    }
}

private enum DraftField: Hashable {
    case hebrew(UUID), meaning(UUID)
}

private enum ImportPhase {
    case choose, recognizing, failed(String), review

    var title: String {
        switch self {
        case .choose: "사진으로 추가"
        case .recognizing: "사진 분석"
        case .failed: "단어 추출 결과"
        case .review: "추출 단어 확인"
        }
    }
}

private enum DraftFilter: String, CaseIterable, Identifiable {
    case all, selected, unselected

    var id: Self { self }

    var label: String {
        switch self {
        case .all: "전체"
        case .selected: "선택됨"
        case .unselected: "미선택"
        }
    }
}

private struct VocabularyCamera: UIViewControllerRepresentable {
    let onPhoto: (Data?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let controller = UIImagePickerController()
        controller.sourceType = .camera
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onPhoto: onPhoto)
    }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onPhoto: (Data?) -> Void

        init(onPhoto: @escaping (Data?) -> Void) {
            self.onPhoto = onPhoto
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            let photo = info[.originalImage] as? UIImage
            onPhoto(photo?.jpegData(compressionQuality: 0.94))
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onPhoto(nil)
        }
    }
}
