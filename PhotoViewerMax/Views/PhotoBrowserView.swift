import SwiftUI
import AppKit

private enum MoveTarget: Identifiable {
    case rejected
    case flagged

    var id: Self { self }

    var status: PhotoStatus {
        switch self {
        case .rejected: return .rejected
        case .flagged: return .flagged
        }
    }

    var folderName: String {
        switch self {
        case .rejected: return "Rejected"
        case .flagged: return "Highlights"
        }
    }

    var label: String {
        switch self {
        case .rejected: return "rejected"
        case .flagged: return "flagged"
        }
    }
}

struct PhotoBrowserView: View {
    @Bindable var library: PhotoLibrary
    let zoom: ZoomController
    let onChangeFolder: () -> Void

    @State private var keyMonitor: Any?
    @State private var pendingMove: MoveTarget?
    @State private var moveResultMessage: String?
    @State private var moveErrorMessage: String?

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            if let photo = library.currentPhoto {
                MainImageView(photo: photo, zoom: zoom)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Spacer()
                Text("No photos in this folder")
                    .foregroundStyle(.secondary)
                Spacer()
            }
            FilmstripView(
                photos: library.photos,
                currentIndex: library.currentIndex,
                onSelect: { library.select($0) }
            )
        }
        .onAppear { installKeyboardMonitor() }
        .onDisappear { removeKeyboardMonitor() }
        .onChange(of: library.currentIndex) { _, _ in preloadNeighbors() }
        .onAppear { preloadNeighbors() }
        .confirmationDialog(
            pendingMove.map {
                "Move \(library.count(for: $0.status)) \($0.label) photo(s) to '\($0.folderName)'?"
            } ?? "",
            isPresented: Binding(
                get: { pendingMove != nil },
                set: { if !$0 { pendingMove = nil } }
            ),
            titleVisibility: .visible
        ) {
            if let target = pendingMove {
                Button("Move", role: .destructive) { performMove(target) }
            }
            Button("Cancel", role: .cancel) { pendingMove = nil }
        }
        .alert(
            "Couldn't move all photos",
            isPresented: Binding(
                get: { moveErrorMessage != nil },
                set: { if !$0 { moveErrorMessage = nil } }
            )
        ) {
            Button("OK") { moveErrorMessage = nil }
        } message: {
            Text(moveErrorMessage ?? "")
        }
    }

    private var toolbar: some View {
        HStack {
            Button("Change Folder…", action: onChangeFolder)
            Text(library.folderURL?.lastPathComponent ?? "")
                .font(.headline)
            Spacer()
            if let moveResultMessage {
                Text(moveResultMessage)
                    .foregroundStyle(.secondary)
            }
            if !library.photos.isEmpty {
                Text("\(library.currentIndex + 1) / \(library.photos.count)")
                    .foregroundStyle(.secondary)
            }
            Menu("Move…") {
                Button("Move Rejected…") {
                    pendingMove = .rejected
                }
                .disabled(library.count(for: .rejected) == 0)

                Button("Move Flagged…") {
                    pendingMove = .flagged
                }
                .disabled(library.count(for: .flagged) == 0)
            }
            .disabled(library.count(for: .rejected) == 0 && library.count(for: .flagged) == 0)
            .fixedSize()
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.bar)
    }

    private func performMove(_ target: MoveTarget) {
        switch library.move(status: target.status, toSubfolder: target.folderName) {
        case .success(let count):
            moveResultMessage = "Moved \(count) photo(s) to \(target.folderName)"
            Task {
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                moveResultMessage = nil
            }
        case .failure(let error):
            moveErrorMessage = error.localizedDescription
        }
        pendingMove = nil
    }

    private func preloadNeighbors() {
        let window = 2
        let lower = max(0, library.currentIndex - window)
        let upper = min(library.photos.count - 1, library.currentIndex + window)
        guard lower <= upper else { return }
        for i in lower...upper {
            FullImageCache.shared.preload(url: library.photos[i].url)
        }
    }

    private func installKeyboardMonitor() {
        keyMonitor = KeyboardShortcutHandler.install(library: library, zoom: zoom)
    }

    private func removeKeyboardMonitor() {
        if let keyMonitor {
            NSEvent.removeMonitor(keyMonitor)
        }
        keyMonitor = nil
    }
}
