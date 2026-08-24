import AppKit
import ImageIO

final class ThumbnailCache {
    static let shared = ThumbnailCache()

    private let cache = NSCache<NSURL, NSImage>()

    func thumbnail(for url: URL, maxPixelSize: CGFloat = 200) async -> NSImage? {
        if let cached = cache.object(forKey: url as NSURL) {
            return cached
        }
        let image = await Task.detached(priority: .userInitiated) {
            Self.generateThumbnail(for: url, maxPixelSize: maxPixelSize)
        }.value
        if let image {
            cache.setObject(image, forKey: url as NSURL)
        }
        return image
    }

    private static func generateThumbnail(for url: URL, maxPixelSize: CGFloat) -> NSImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
            kCGImageSourceCreateThumbnailWithTransform: true
        ]
        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        return NSImage(cgImage: cgImage, size: .zero)
    }
}

final class FullImageCache {
    static let shared = FullImageCache()

    private let cache = NSCache<NSURL, NSImage>()

    func image(for url: URL) async -> NSImage? {
        if let cached = cache.object(forKey: url as NSURL) {
            return cached
        }
        let image = await Task.detached(priority: .userInitiated) {
            NSImage(contentsOf: url)
        }.value
        if let image {
            cache.setObject(image, forKey: url as NSURL)
        }
        return image
    }

    func preload(url: URL) {
        guard cache.object(forKey: url as NSURL) == nil else { return }
        Task.detached(priority: .background) { [self] in
            if let image = NSImage(contentsOf: url) {
                cache.setObject(image, forKey: url as NSURL)
            }
        }
    }
}
