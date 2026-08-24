import Foundation
import Observation

@Observable
final class ZoomController {
    var scale: CGFloat = 1.0
    var offset: CGSize = .zero

    private let minScale: CGFloat = 1.0
    private let maxScale: CGFloat = 5.0
    private let toggleScale: CGFloat = 2.5
    private let step: CGFloat = 0.5

    func reset() {
        scale = minScale
        offset = .zero
    }

    func toggleFit() {
        if scale > minScale {
            reset()
        } else {
            setScale(toggleScale)
        }
    }

    func zoomIn() { setScale(scale + step) }
    func zoomOut() { setScale(scale - step) }

    func setScale(_ newValue: CGFloat) {
        scale = min(max(minScale, newValue), maxScale)
        if scale <= minScale { offset = .zero }
    }

    func pan(by translation: CGSize, startingFrom base: CGSize) {
        offset = CGSize(width: base.width + translation.width, height: base.height + translation.height)
    }
}
