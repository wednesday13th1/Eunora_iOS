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

    func image(name: String, pixels: Int, cover:CGSize?=nil) async -> CGImage? {
        let size = max(32, ((pixels + 31) / 32) * 32)
        let key = "\(name)@\(size)" + (cover.map { "-cover-\(Int($0.width))-\(Int($0.height))" } ?? "")
        if let image = cache.object(forKey: key as NSString) { return image }
        if let task = pending[key] { return await task.value }
        let task = Task.detached(priority: .userInitiated) { () -> CGImage? in
            guard let url = Bundle.main.url(forResource: name, withExtension: "png"),
                  let source = CGImageSourceCreateWithURL(url as CFURL, [kCGImageSourceShouldCache: false] as CFDictionary) else { return nil }
            var decodeSize=size
            if let cover,let properties=CGImageSourceCopyPropertiesAtIndex(source,0,nil) as? [CFString:Any],let w=properties[kCGImagePropertyPixelWidth] as? NSNumber,let h=properties[kCGImagePropertyPixelHeight] as? NSNumber {
                decodeSize=max(size,Int(ceil(max(cover.width/w.doubleValue,cover.height/h.doubleValue)*max(w.doubleValue,h.doubleValue))))
            }
            return CGImageSourceCreateThumbnailAtIndex(source, 0, [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: decodeSize,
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
    var mode:ContentMode? = .fit
    @Environment(\.displayScale) private var scale
    @State private var bitmap: CGImage?
    var body: some View {
        Group {
            if let bitmap { if let mode { Image(decorative:bitmap,scale:scale).resizable().aspectRatio(contentMode:mode) } else { Image(decorative:bitmap,scale:scale).resizable() } }
            else { Color.clear }
        }
        .frame(width: width, height: height).clipped()
        .task(id: "\(name)-\(Int(width*scale))x\(Int(height*scale))-\(String(describing:mode))") {
            let loaded = await ArtworkCache.shared.image(name:name,pixels:Int(max(width,height)*scale),cover:mode == .fill ? CGSize(width:width*scale,height:height*scale) : nil)
            guard !Task.isCancelled else { return }
            bitmap = loaded
        }
        .accessibilityHidden(true)
    }
}
