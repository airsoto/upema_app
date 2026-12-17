import SwiftUI
import WebKit
import UIKit

struct AscensorView: View {
    @EnvironmentObject private var catalog: CatalogStore
    @State private var destination: Int?
    @State private var showFloor = false

    var body: some View {
        ElevatorCabin { floor in
            guard (1...3).contains(floor), !showFloor else { return }
            destination = floor
            showFloor = true
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.286, green: 0.161, blue: 0.216))
        .ignoresSafeArea(edges: .top)
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $showFloor) {
            Group {
                switch destination {
                case 2:
                    SongQuizGameView(songs: catalog.playableSongs)
                case 3:
                    LyricsQuizGameView()
                default:
                    HistoryView()
                }
            }
            .toolbar(.visible, for: .navigationBar)
        }
    }
}

private struct ElevatorCabin: UIViewRepresentable {
    let onFloor: (Int) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onFloor: onFloor) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.userContentController.add(context.coordinator, name: "floor")
        // Native haptic feedback supplements Web Audio on iOS.
        config.userContentController.add(context.coordinator, name: "haptic")
        let script = """
        document.addEventListener('click', function(e) {
            if (e.target.closest('.floor') && !busy) {
                window.webkit.messageHandlers.haptic.postMessage('press');
            }
        }, true);
        """
        config.userContentController.addUserScript(WKUserScript(source: script, injectionTime: .atDocumentEnd, forMainFrameOnly: true))
        let view = WKWebView(frame: .zero, configuration: config)
        view.isOpaque = false
        view.backgroundColor = UIColor(red: 0.286, green: 0.161, blue: 0.216, alpha: 1)
        view.scrollView.backgroundColor = view.backgroundColor
        view.scrollView.isScrollEnabled = false
        view.scrollView.bounces = false
        view.scrollView.contentInsetAdjustmentBehavior = .never
        if let url = Bundle.main.url(forResource: "ascensor_pinguino_animado", withExtension: "html") {
            view.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        } else {
            view.loadHTMLString("<html><body style='background:#492937;color:white;font:18px system-ui'>Ascensor no disponible. Falta el recurso local.</body></html>", baseURL: nil)
        }
        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        context.coordinator.onFloor = onFloor
    }

    static func dismantleUIView(_ uiView: WKWebView, coordinator: Coordinator) {
        uiView.configuration.userContentController.removeScriptMessageHandler(forName: "floor")
        uiView.configuration.userContentController.removeScriptMessageHandler(forName: "haptic")
        uiView.stopLoading()
    }

    final class Coordinator: NSObject, WKScriptMessageHandler {
        var onFloor: (Int) -> Void
        init(onFloor: @escaping (Int) -> Void) { self.onFloor = onFloor }

        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            guard message.frameInfo.isMainFrame else { return }
            if message.name == "haptic" {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            } else if message.name == "floor", let floor = message.body as? Int, (1...3).contains(floor) {
                onFloor(floor)
            }
        }
    }
}
