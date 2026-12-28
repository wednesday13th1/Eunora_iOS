import SwiftUI
import ImageIO

// Decode only at the requested display size; identical concurrent loads share one task.
actor ArtworkCache {
    static let shared = ArtworkCache()
    private let cache: NSCache<NSString, CGImage> = {
        let cache = NSCache<NSString, CGImage>()
        cache.totalCostLimit = 40 * 1024 * 1024
        cache.countLimit = 100
        return cache
    }()
    private var pending: [String: Task<CGImage?, Never>] = [:]

    func image(name: String, pixels: Int) async -> CGImage? {
        let size = max(32, ((pixels + 31) / 32) * 32)
        let key = "\(name)@\(size)"
        if let image = cache.object(forKey: key as NSString) { return image }
        if let task = pending[key] { return await task.value }
        let task = Task.detached(priority: .userInitiated) { () -> CGImage? in
            guard let url = Bundle.main.url(forResource: name, withExtension: "png"),
                  let source = CGImageSourceCreateWithURL(url as CFURL, [kCGImageSourceShouldCache: false] as CFDictionary) else { return nil }
            return CGImageSourceCreateThumbnailAtIndex(source, 0, [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: size,
                kCGImageSourceShouldCacheImmediately: true
            ] as CFDictionary)
        }
        pending[key] = task
        let image = await task.value
        pending[key] = nil
        if let image { cache.setObject(image, forKey: key as NSString, cost: image.bytesPerRow * image.height) }
        return image
    }
}

struct WebArtwork: View {
    let name: String
    var width: CGFloat
    var height: CGFloat
    @Environment(\.displayScale) private var scale
    @State private var bitmap: CGImage?
    var body: some View {
        Group {
            if let bitmap { Image(decorative: bitmap, scale: scale).resizable().scaledToFit() }
            else { Color.clear }
        }
        .frame(width: width, height: height)
        .task(id: "\(name)-\(Int(max(width, height) * scale))") {
            let loaded = await ArtworkCache.shared.image(name: name, pixels: Int(max(width, height) * scale))
            guard !Task.isCancelled else { return }
            bitmap = loaded
        }
        .accessibilityHidden(true)
    }
}
