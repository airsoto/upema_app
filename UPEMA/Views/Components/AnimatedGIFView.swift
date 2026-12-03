import ImageIO
import SwiftUI
import UIKit

struct AnimatedGIFView: UIViewRepresentable {
    let resourceName: String
    let isAnimating: Bool

    func makeUIView(context: Context) -> GIFContainerView {
        GIFContainerView(animation: GIFAnimation.load(named: resourceName))
    }

    func updateUIView(_ containerView: GIFContainerView, context: Context) {
        containerView.setAnimating(isAnimating)
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: GIFContainerView, context: Context) -> CGSize? {
        guard let width = proposal.width, let height = proposal.height else { return nil }
        return CGSize(width: width, height: height)
    }
}

final class GIFContainerView: UIView {
    private let imageView = UIImageView()

    init(animation: GIFAnimation?) {
        super.init(frame: .zero)

        backgroundColor = .black
        clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .black
        imageView.clipsToBounds = true
        addSubview(imageView)

        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            imageView.topAnchor.constraint(equalTo: topAnchor),
            imageView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        if let animation {
            imageView.image = animation.frames.first
            imageView.animationImages = animation.frames
            imageView.animationDuration = animation.duration
            imageView.animationRepeatCount = 0
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setAnimating(_ isAnimating: Bool) {
        if isAnimating {
            if !imageView.isAnimating { imageView.startAnimating() }
        } else if imageView.isAnimating {
            imageView.stopAnimating()
        }
    }
}

struct GIFAnimation {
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
