import SwiftUI

struct FilmstripView: View {
    let photos: [PhotoItem]
    let currentIndex: Int
    let onSelect: (PhotoItem) -> Void

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 6) {
                    ForEach(Array(photos.enumerated()), id: \.element.id) { index, photo in
                        FilmstripThumbnailView(photo: photo, isSelected: index == currentIndex)
                            .id(photo.id)
                            .onTapGesture { onSelect(photo) }
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 10)
            }
            .frame(height: 90)
            .background(.black.opacity(0.85))
            .onChange(of: currentIndex) { _, newValue in
                guard photos.indices.contains(newValue) else { return }
                withAnimation {
                    proxy.scrollTo(photos[newValue].id, anchor: .center)
                }
            }
        }
    }
}
