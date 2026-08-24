import SwiftUI
import AppKit

struct MainImageView: View {
    let photo: PhotoItem
    let zoom: ZoomController

    @State private var image: NSImage?
    @State private var dragStartOffset: CGSize = .zero

    var body: some View {
        ZStack {
            Color.black
            if let image {
                Image(nsImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .scaleEffect(zoom.scale)
                    .offset(zoom.offset)
                    .gesture(
                        MagnificationGesture()
                            .onChanged { value in zoom.setScale(value) }
                    )
                    .simultaneousGesture(
                        DragGesture()
                            .onChanged { value in
                                guard zoom.scale > 1.0 else { return }
                                zoom.pan(by: value.translation, startingFrom: dragStartOffset)
                            }
                            .onEnded { _ in dragStartOffset = zoom.offset }
                    )
                    .animation(.easeInOut(duration: 0.15), value: zoom.scale)
            } else {
                ProgressView()
                    .tint(.white)
            }

            VStack {
                HStack {
                    Spacer()
                    statusBadge
                }
                Spacer()
            }
            .padding(12)
        }
        .clipped()
        .task(id: photo.id) {
            zoom.reset()
            dragStartOffset = .zero
            image = await FullImageCache.shared.image(for: photo.url)
        }
    }

    @ViewBuilder
    private var statusBadge: some View {
        switch photo.status {
        case .flagged:
            Image(systemName: "flag.fill")
                .foregroundStyle(.green)
                .padding(8)
                .background(.black.opacity(0.5), in: Circle())
        case .rejected:
            Image(systemName: "xmark.circle.fill")
                .foregroundStyle(.red)
                .padding(8)
                .background(.black.opacity(0.5), in: Circle())
        case .none:
            EmptyView()
        }
    }

}
