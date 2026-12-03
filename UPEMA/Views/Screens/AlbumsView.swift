import SwiftUI

struct AlbumsView: View {
    @EnvironmentObject private var catalog: CatalogStore
    private let columns = [GridItem(.adaptive(minimum: 150, maximum: 220), spacing: 18, alignment: .top)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, alignment: .leading, spacing: 22) {
                ForEach(catalog.albums) { album in
                    NavigationLink(value: album) {
                        VStack(alignment: .leading, spacing: 7) {
                            GeometryReader { proxy in
                                ArtworkView(urlString: album.portadaURL, size: proxy.size.width, cornerRadius: 18)
                            }
                            .aspectRatio(1, contentMode: .fit)
                            .clipped()
                            Text(album.titulo)
                                .font(.headline)
                                .lineLimit(2)
                                .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading)
                            Text(album.subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }.buttonStyle(.plain)
                }
            }.padding()
        }
        .background(Color.black)
        .navigationTitle("Álbumes")
        .navigationDestination(for: Album.self) { AlbumDetailView(album: $0) }
    }
}

struct AlbumDetailView: View {
    let album: Album
    @EnvironmentObject private var player: PlayerStore

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                VStack(spacing: 13) {
                    ArtworkView(urlString: album.portadaURL, size: 245, cornerRadius: 24).shadow(radius: 24, y: 12)
                    Text(album.titulo).font(.title2.bold()).multilineTextAlignment(.center)
                    Text([album.tipo, album.subtitle].compactMap { $0 }.joined(separator: " · ")).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    HStack(spacing: 12) {
                        Button { player.playAll(album.canciones) } label: { Label("Reproducir", systemImage: "play.fill") }
                            .buttonStyle(.borderedProminent)
                            .disabled(!album.canciones.contains { $0.hasPlayableSource })
                        Button { player.playAll(album.canciones, shuffled: true) } label: { Image(systemName: "shuffle") }
                            .buttonStyle(.bordered)
                            .disabled(!album.canciones.contains { $0.hasPlayableSource })
                    }
                }.padding(.bottom, 24)
                if album.canciones.isEmpty {
                    ContentUnavailableView("Sin canciones", systemImage: "music.note.slash", description: Text("Este apartado no contiene entradas en el catálogo definitivo."))
                        .padding(.vertical, 30)
                } else {
                    ForEach(album.canciones) { song in
                        SongRow(song: song, context: album.canciones).padding(.vertical, 7)
                        Divider().padding(.leading, 48)
                    }
                }
            }.padding()
        }
        .background(Color.black)
        .navigationBarTitleDisplayMode(.inline)
    }
}
