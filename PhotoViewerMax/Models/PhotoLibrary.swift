import Foundation
import Observation

enum MoveError: LocalizedError {
    case partialFailure(moved: Int, failed: [String])

    var errorDescription: String? {
        switch self {
        case .partialFailure(let moved, let failed):
            return "Moved \(moved) photo(s), but failed to move: \(failed.joined(separator: ", "))"
        }
    }
}

@Observable
final class PhotoLibrary {
    private(set) var folderURL: URL?
    private(set) var photos: [PhotoItem] = []
    var currentIndex: Int = 0

    private var statuses: [String: PhotoStatus] = [:]
    private let sidecarStore = PhotoSidecarStore()

    var currentPhoto: PhotoItem? {
        photos.indices.contains(currentIndex) ? photos[currentIndex] : nil
    }

    func count(for status: PhotoStatus) -> Int {
        photos.filter { $0.status == status }.count
    }

    func loadFolder(_ url: URL) {
        statuses = sidecarStore.load(from: url)
        let urls = FileEnumerator.supportedImageURLs(in: url)
        photos = urls.map { PhotoItem(url: $0, status: statuses[$0.lastPathComponent] ?? .none) }
        folderURL = url
        currentIndex = 0
    }

    func reset() {
        folderURL = nil
        photos = []
        currentIndex = 0
        statuses = [:]
    }

    func next() {
        guard currentIndex < photos.count - 1 else { return }
        currentIndex += 1
    }

    func previous() {
        guard currentIndex > 0 else { return }
        currentIndex -= 1
    }

    func select(_ photo: PhotoItem) {
        guard let index = photos.firstIndex(where: { $0.id == photo.id }) else { return }
        currentIndex = index
    }

    func setCurrentStatus(_ status: PhotoStatus) {
        guard photos.indices.contains(currentIndex) else { return }
        photos[currentIndex].status = status
        statuses[photos[currentIndex].filename] = status
        guard let folderURL else { return }
        sidecarStore.scheduleSave(statuses, to: folderURL)
    }

    func cycleCurrentStatus() {
        guard let current = currentPhoto else { return }
        switch current.status {
        case .none:
            setCurrentStatus(.flagged)
        case .flagged:
            setCurrentStatus(.rejected)
        case .rejected:
            setCurrentStatus(.none)
        }
    }

    func move(status: PhotoStatus, toSubfolder folderName: String) -> Result<Int, Error> {
        guard let folderURL else { return .success(0) }
        let matching = photos.filter { $0.status == status }
        guard !matching.isEmpty else { return .success(0) }

        let destFolder = folderURL.appendingPathComponent(folderName)
        do {
            try FileManager.default.createDirectory(at: destFolder, withIntermediateDirectories: true)
        } catch {
            return .failure(error)
        }

        var movedFilenames: Set<String> = []
        var failedFilenames: [String] = []

        for item in matching {
            let destURL = Self.uniqueDestination(for: destFolder.appendingPathComponent(item.filename))
            do {
                try FileManager.default.moveItem(at: item.url, to: destURL)
                movedFilenames.insert(item.filename)
            } catch {
                failedFilenames.append(item.filename)
            }
        }

        photos.removeAll { movedFilenames.contains($0.filename) }
        for name in movedFilenames { statuses.removeValue(forKey: name) }
        sidecarStore.save(statuses, to: folderURL)

        if currentIndex >= photos.count {
            currentIndex = max(0, photos.count - 1)
        }

        if failedFilenames.isEmpty {
            return .success(movedFilenames.count)
        } else {
            return .failure(MoveError.partialFailure(moved: movedFilenames.count, failed: failedFilenames))
        }
    }

    private static func uniqueDestination(for url: URL) -> URL {
        var candidate = url
        var counter = 1
        let baseName = url.deletingPathExtension().lastPathComponent
        let ext = url.pathExtension
        while FileManager.default.fileExists(atPath: candidate.path) {
            let newName = ext.isEmpty ? "\(baseName) (\(counter))" : "\(baseName) (\(counter)).\(ext)"
            candidate = url.deletingLastPathComponent().appendingPathComponent(newName)
            counter += 1
        }
        return candidate
    }
}
