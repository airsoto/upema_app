import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var catalog: CatalogStore
    @EnvironmentObject private var player: PlayerStore
    @State private var query = ""

    private var results: [Song] {
        guard !query.isEmpty else { return [] }
        return catalog.songs.filter {
            $0.titulo.localizedCaseInsensitiveContains(query) ||
            $0.albumTitle.localizedCaseInsensitiveContains(query) ||
            ($0.lyrics?.localizedCaseInsensitiveContains(query) == true)
        }
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 22) {
                brandHeader
                if query.isEmpty {
                    hero
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(spacing: 15) {
                            ForEach(catalog.albums.prefix(8)) { album in
                                NavigationLink(value: album) {
                                    VStack(alignment: .leading, spacing: 7) {
                                        ArtworkView(urlString: album.portadaURL, size: 150, cornerRadius: 18)
                                        Text(album.titulo)
                                            .font(.subheadline.weight(.semibold))
                                            .lineLimit(2)
                                            .minimumScaleFactor(0.7)
                                            .allowsTightening(true)
                                            .frame(width: 150, minHeight: 38, alignment: .topLeading)
                                        Text(album.anio.map(String.init) ?? "").font(.caption).foregroundStyle(.secondary)
                                    }
                                }.buttonStyle(.plain)
                            }
                        }.padding(.horizontal)
                    }.padding(.horizontal, -16)

                    sectionTitle("Con audio", caption: "Selección reproducible del catálogo")
                    ForEach(Array(catalog.playableSongs.prefix(10))) { song in
                        SongRow(song: song, context: catalog.playableSongs, showArtwork: true)
                        Divider().padding(.leading, 60)
                    }
                } else if results.isEmpty {
                    ContentUnavailableView.search(text: query)
                } else {
                    Text("\(results.count) resultados").font(.headline)
                    ForEach(results) { song in SongRow(song: song, context: results, showArtwork: true); Divider().padding(.leading, 60) }
                }
            }.padding()
        }
        .background(Color.black)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: Album.self) { AlbumDetailView(album: $0) }
        .searchable(text: $query, prompt: "Canciones, álbumes o letras")
    }

    private var brandHeader: some View {
        HStack(spacing: 12) {
            Image("AppLogo")
                .resizable()
                .scaledToFill()
                .frame(width: 84, height: 84)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            Text("Un Pingüino En Mi Ascensor")
                .font(.title2.bold())
                .lineLimit(2)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var hero: some View {
        ZStack {
            LinearGradient(colors: [.upemaOrange, .upemaOrange.opacity(0.25), .upemaPanel], startPoint: .topLeading, endPoint: .bottomTrailing)
            HStack(spacing: 10) {
                Button { player.playAll(catalog.playableSongs, shuffled: true) } label: {
                    Label("Comenzar a escuchar", systemImage: "play.fill")
                        .font(.subheadline.weight(.semibold))
                }
                .buttonStyle(.borderedProminent).tint(.white).foregroundStyle(.black)
                Button { player.playAll(catalog.playableSongs, shuffled: true) } label: { Image(systemName: "shuffle") }
                    .buttonStyle(.bordered)
                    .accessibilityLabel("Comenzar una reproducción aleatoria")
            }
            .padding(.horizontal, 12)
        }
        .frame(height: 96)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func sectionTitle(_ title: String, caption: String) -> some View {
        VStack(alignment: .leading, spacing: 3) { Text(title).font(.title2.bold()); Text(caption).font(.subheadline).foregroundStyle(.secondary) }
    }
}
