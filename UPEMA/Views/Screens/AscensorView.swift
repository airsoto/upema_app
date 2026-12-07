import SwiftUI

struct AscensorView: View {
    @EnvironmentObject private var catalog: CatalogStore
    @State private var selectedFloor = 1

    var body: some View {
        VStack(spacing: 0) {
            floorSelector
                .padding(.horizontal)
                .padding(.vertical, 10)

            Group {
                switch selectedFloor {
                case 2:
                    SongQuizGameView(songs: catalog.playableSongs)
                case 3:
                    constructionView
                default:
                    HistoryView(showsNavigationTitle: false)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color.black)
        .navigationTitle("Ascensor")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var floorSelector: some View {
        HStack(spacing: 8) {
            floorButton(1, title: "El grupo", icon: "person.2.fill")
            floorButton(2, title: "Juego", icon: "gamecontroller.fill")
            floorButton(3, title: "Trivial", icon: "questionmark.circle.fill")
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Plantas del ascensor")
    }

    private func floorButton(_ floor: Int, title: String, icon: String) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) { selectedFloor = floor }
        } label: {
            VStack(spacing: 4) {
                Text("Planta \(floor)")
                    .font(.caption2.weight(.semibold))
                    .lineLimit(1)
                Label(title, systemImage: icon)
                    .font(.caption.weight(.bold))
                    .labelStyle(.titleAndIcon)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundStyle(selectedFloor == floor ? .black : .white)
            .background(selectedFloor == floor ? Color.orange : Color.white.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Planta \(floor): \(title)")
    }

    private var constructionView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "hammer.fill")
                .font(.system(size: 58))
                .foregroundStyle(.orange)
            Text("Trivial pingüino")
                .font(.largeTitle.bold())
            Text("En construcción")
                .font(.title3)
                .foregroundStyle(.secondary)
            Spacer()
        }
    }
}
