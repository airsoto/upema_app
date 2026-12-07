import SwiftUI

struct AlbumsView: View {
    @EnvironmentObject private var catalog: CatalogStore
    @EnvironmentObject private var favorites: FavoriteStore
    private let columns = [GridItem(.adaptive(minimum: 150, maximum: 220), spacing: 18, alignment: .top)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, alignment: .leading, spacing: 22) {
                ForEach(catalog.albums) { album in
                    ZStack(alignment: .topTrailing) {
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
                                    .minimumScaleFactor(0.72)
                                    .allowsTightening(true)
                                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading)
                                Text(album.subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }.buttonStyle(.plain)
                        Button { favorites.toggle(album) } label: {
                            Image(systemName: favorites.contains(album) ? "heart.fill" : "heart")
                                .font(.headline)
                                .foregroundStyle(favorites.contains(album) ? Color.upemaOrange : .white)
                                .padding(10)
                                .background(.black.opacity(0.72), in: Circle())
                        }
                        .padding(8)
                        .accessibilityLabel(favorites.contains(album) ? "Quitar álbum de favoritos" : "Añadir álbum a favoritos")
                    }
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
    @EnvironmentObject private var favorites: FavoriteStore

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
                        Button { favorites.toggle(album) } label: {
                            Image(systemName: favorites.contains(album) ? "heart.fill" : "heart")
                        }
                        .buttonStyle(.bordered)
                        .accessibilityLabel(favorites.contains(album) ? "Quitar álbum de favoritos" : "Añadir álbum a favoritos")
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
