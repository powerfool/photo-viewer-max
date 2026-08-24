import SwiftUI
import AppKit

struct FilmstripThumbnailView: View {
    let photo: PhotoItem
    let isSelected: Bool

    @State private var thumbnail: NSImage?

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Group {
                if let thumbnail {
                    Image(nsImage: thumbnail)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    Rectangle().fill(Color.gray.opacity(0.3))
                }
            }
            .frame(width: 90, height: 70)
            .clipped()
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 3)
            )

            statusBadge
                .padding(3)
        }
        .task(id: photo.id) {
            thumbnail = await ThumbnailCache.shared.thumbnail(for: photo.url)
        }
    }

    @ViewBuilder
    private var statusBadge: some View {
        switch photo.status {
        case .flagged:
            Image(systemName: "flag.fill")
                .font(.caption2)
                .foregroundStyle(.white)
                .padding(3)
                .background(.green, in: Circle())
        case .rejected:
            Image(systemName: "xmark.circle.fill")
                .font(.caption2)
                .foregroundStyle(.white)
                .padding(3)
                .background(.red, in: Circle())
        case .none:
            EmptyView()
        }
    }
}
