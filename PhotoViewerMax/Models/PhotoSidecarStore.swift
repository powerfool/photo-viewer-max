import Foundation

private struct SidecarEntry: Codable {
    var status: PhotoStatus
}

private struct SidecarIndex: Codable {
    var version: Int = 1
    var photos: [String: SidecarEntry] = [:]
}

final class PhotoSidecarStore {
    private static let fileName = ".photoviewer-state.json"

    private var pendingSaveTask: Task<Void, Never>?

    func load(from folderURL: URL) -> [String: PhotoStatus] {
        let fileURL = folderURL.appendingPathComponent(Self.fileName)
        guard let data = try? Data(contentsOf: fileURL),
              let index = try? JSONDecoder().decode(SidecarIndex.self, from: data) else {
            return [:]
        }
        return index.photos.mapValues { $0.status }
    }

    func scheduleSave(_ statuses: [String: PhotoStatus], to folderURL: URL) {
        pendingSaveTask?.cancel()
        pendingSaveTask = Task {
            try? await Task.sleep(nanoseconds: 300_000_000)
            guard !Task.isCancelled else { return }
            self.save(statuses, to: folderURL)
        }
    }

    func save(_ statuses: [String: PhotoStatus], to folderURL: URL) {
        var index = SidecarIndex()
        for (name, status) in statuses where status != .none {
            index.photos[name] = SidecarEntry(status: status)
        }
        let fileURL = folderURL.appendingPathComponent(Self.fileName)
        guard let data = try? JSONEncoder().encode(index) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
