import Foundation

struct PhotoItem: Identifiable, Equatable {
    let url: URL
    var status: PhotoStatus

    var id: URL { url }
    var filename: String { url.lastPathComponent }

    init(url: URL, status: PhotoStatus = .none) {
        self.url = url
        self.status = status
    }
}
