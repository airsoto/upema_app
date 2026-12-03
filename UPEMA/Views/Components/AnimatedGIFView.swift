import ImageIO
import SwiftUI
import UIKit

struct AnimatedGIFView: UIViewRepresentable {
    let resourceName: String
    let isAnimating: Bool

    func makeUIView(context: Context) -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .black
        imageView.clipsToBounds = true

        if let animation = GIFAnimation.load(named: resourceName) {
            imageView.image = animation.frames.first
            imageView.animationImages = animation.frames
            imageView.animationDuration = animation.duration
            imageView.animationRepeatCount = 0
        }
        return imageView
    }

    func updateUIView(_ imageView: UIImageView, context: Context) {
        if isAnimating {
            if !imageView.isAnimating { imageView.startAnimating() }
        } else if imageView.isAnimating {
            imageView.stopAnimating()
        }
    }
}

private struct GIFAnimation {
    let frames: [UIImage]
    let duration: TimeInterval

    static func load(named name: String) -> GIFAnimation? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "gif"),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }

        var frames: [UIImage] = []
        var duration: TimeInterval = 0

        for index in 0..<CGImageSourceGetCount(source) {
            guard let cgImage = CGImageSourceCreateImageAtIndex(source, index, nil) else { continue }
            frames.append(UIImage(cgImage: cgImage))
            duration += frameDuration(at: index, source: source)
        }

        guard !frames.isEmpty else { return nil }
        return GIFAnimation(frames: frames, duration: max(duration, Double(frames.count) * 0.06))
    }

    private static func frameDuration(at index: Int, source: CGImageSource) -> TimeInterval {
        guard let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [String: Any],
              let gif = properties[kCGImagePropertyGIFDictionary as String] as? [String: Any] else { return 0.1 }

        let unclamped = gif[kCGImagePropertyGIFUnclampedDelayTime as String] as? TimeInterval
        let clamped = gif[kCGImagePropertyGIFDelayTime as String] as? TimeInterval
        let delay = unclamped ?? clamped ?? 0.1
        return delay < 0.02 ? 0.1 : delay
    }
}
