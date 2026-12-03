import SwiftUI

struct ArtworkView: View {
    let urlString: String?
    var size: CGFloat? = nil
    var cornerRadius: CGFloat = 14

    @ViewBuilder
    var body: some View {
        Group {
            if let assetName = urlString?.replacingOccurrences(of: "asset://", with: ""),
               urlString?.hasPrefix("asset://") == true {
                Image(assetName).resizable().scaledToFill()
            } else {
                AsyncImage(url: urlString.flatMap(URL.init(string:))) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        placeholder
                    }
                }
            }
        }
        .frame(width: size, height: size)
        .aspectRatio(1, contentMode: .fill)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }

    private var placeholder: some View {
        ZStack {
            LinearGradient(colors: [.upemaOrange.opacity(0.9), .black], startPoint: .topLeading, endPoint: .bottomTrailing)
            Image(systemName: "music.note")
                .font(.system(size: (size ?? 100) * 0.28, weight: .bold))
                .foregroundStyle(.white.opacity(0.9))
        }
    }
}

extension Color {
    static let upemaOrange = Color(red: 1, green: 0.52, blue: 0.08)
    static let upemaPanel = Color(red: 0.08, green: 0.09, blue: 0.11)
}
