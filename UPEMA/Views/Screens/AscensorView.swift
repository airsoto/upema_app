import SwiftUI
import WebKit
import UIKit

struct AscensorView: View {
    @EnvironmentObject private var catalog: CatalogStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var destination: Int?

    var body: some View {
        ZStack {
            ElevatorCabin { floor in
                guard (1...3).contains(floor), destination == nil else { return }
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.48)) {
                    destination = floor
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(red: 0.286, green: 0.161, blue: 0.216))
            .ignoresSafeArea(edges: .top)
            .accessibilityHidden(destination != nil)
            .allowsHitTesting(destination == nil)

            if let floor = destination {
                VStack(spacing: 0) {
                    floorHeader(floor)
                    Group {
                        switch floor {
                        case 2: SongQuizGameView(songs: catalog.playableSongs)
                        case 3: LyricsQuizGameView()
                        default: HistoryView(showsNavigationTitle: false)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .background(Color.black)
                .transition(reduceMotion ? .opacity : .move(edge: .top))
                .zIndex(1)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private func floorHeader(_ floor: Int) -> some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.42)) { destination = nil }
            } label: {
                Label("Ascensor", systemImage: "chevron.up")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color(red: 0.99, green: 0.82, blue: 0.39))
            }
            Spacer(minLength: 4)
            HStack(spacing: 8) {
                Text(String(floor))
                    .font(.system(size: 28, weight: .heavy, design: .serif))
                    .foregroundStyle(Color(red: 0.24, green: 0.10, blue: 0.04))
                    .frame(width: 48, height: 48)
                    .background(RadialGradient(colors: [Color(red: 1, green: 0.95, blue: 0.67), .orange], center: .topLeading, startRadius: 2, endRadius: 48), in: Circle())
                    .overlay(Circle().strokeBorder(Color(red: 0.46, green: 0.25, blue: 0.08), lineWidth: 3))
                    .overlay(Circle().inset(by: 5).strokeBorder(.yellow.opacity(0.9), lineWidth: 2))
                    .shadow(color: .black.opacity(0.8), radius: 2, y: 3)
                Text(floor == 1 ? "El grupo" : floor == 2 ? "Juego musical" : "Trivial letras")
                    .font(.system(.subheadline, design: .serif).bold())
                    .foregroundStyle(Color(red: 0.23, green: 0.10, blue: 0.04))
                    .padding(9)
                    .background(Color(red: 1, green: 0.89, blue: 0.65), in: RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(.brown, lineWidth: 2))
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Planta \(floor)")
            Spacer(minLength: 4)
        }
        .padding(10)
        .background(Color(red: 0.33, green: 0.15, blue: 0.12))
        .overlay(alignment: .bottom) { Rectangle().fill(.orange).frame(height: 2) }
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
