import SwiftUI

struct PlaylistsView: View {
    @EnvironmentObject private var playlists: PlaylistStore
    @EnvironmentObject private var favorites: FavoriteStore
    @State private var showCreate = false
    @State private var name = ""

    var body: some View {
        List {
            Section {
                NavigationLink {
                    FavoritesView()
                } label: {
                    HStack(spacing: 14) {
                        Image("FavoritesPenguin")
                            .resizable().scaledToFit()
                            .frame(width: 58, height: 58)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .accessibilityHidden(true)
                        VStack(alignment: .leading) {
                            Text("Favoritas").font(.headline)
                            Text(favoritesSummary).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            } header: {
                Text("Colecciones")
            }

            Section {
                if playlists.playlists.isEmpty {
                    Text("Crea una lista y añade canciones desde el menú •••.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(playlists.playlists) { playlist in
                        NavigationLink(value: playlist) {
                            HStack(spacing: 14) {
                                Image("PlaylistPenguin")
                                    .resizable().scaledToFit()
                                    .frame(width: 58, height: 58)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                    .accessibilityHidden(true)
                                VStack(alignment: .leading) { Text(playlist.name).font(.headline); Text("\(playlist.songIDs.count) canciones").font(.caption).foregroundStyle(.secondary) }
                            }
                        }
                    }.onDelete(perform: playlists.delete)
                }
            } header: {
                Text("Tus listas")
            }
        }
        .scrollContentBackground(.hidden).background(Color.black)
        .navigationTitle("Listas")
        .toolbar { Button { showCreate = true } label: { Image(systemName: "plus") } }
        .navigationDestination(for: SavedPlaylist.self) { PlaylistDetailView(playlistID: $0.id) }
        .alert("Nueva lista", isPresented: $showCreate) {
            TextField("Nombre", text: $name)
            Button("Crear") { playlists.create(name: name); name = "" }
            Button("Cancelar", role: .cancel) { name = "" }
        }
    }

    private var favoritesSummary: String {
        let songs = favorites.songIDs.count
        let albums = favorites.albumIDs.count
        return "\(songs) canciones · \(albums) álbumes"
    }
}

struct FavoritesView: View {
    @EnvironmentObject private var favorites: FavoriteStore
    @EnvironmentObject private var catalog: CatalogStore
    @EnvironmentObject private var player: PlayerStore

    private var albums: [Album] {
        favorites.albumIDs.compactMap { catalog.album(withID: $0) }.sorted {
            if $0.anio != $1.anio { return ($0.anio ?? .max) < ($1.anio ?? .max) }
            return $0.titulo.localizedCaseInsensitiveCompare($1.titulo) == .orderedAscending
        }
    }

    private var songs: [Song] {
        favorites.songIDs.compactMap { catalog.song(withID: $0) }.sorted {
            $0.titulo.localizedCaseInsensitiveCompare($1.titulo) == .orderedAscending
        }
    }

    var body: some View {
        Group {
            if albums.isEmpty && songs.isEmpty {
                ContentUnavailableView("Sin favoritas", systemImage: "heart", description: Text("Pulsa el corazón de una canción o un álbum para guardarlo aquí."))
            } else {
                List {
                    if !songs.isEmpty {
                        Section {
                            Button { player.playAll(songs) } label: {
                                Label("Reproducir canciones favoritas", systemImage: "play.fill")
                            }
                            .disabled(!songs.contains { $0.hasPlayableSource })
                        }
                    }
                    if !albums.isEmpty {
                        Section("Álbumes") {
                            ForEach(albums) { album in
                                NavigationLink {
                                    AlbumDetailView(album: album)
                                } label: {
                                    HStack(spacing: 12) {
                                        ArtworkView(urlString: album.portadaURL, size: 52, cornerRadius: 10)
                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(album.titulo).font(.headline)
                                            Text(album.subtitle).font(.caption).foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    if !songs.isEmpty {
                        Section("Canciones") {
                            ForEach(songs) { song in
                                SongRow(song: song, context: songs, showArtwork: true)
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color.black)
            }
        }
        .navigationTitle("Favoritas")
    }
}

struct PlaylistDetailView: View {
    let playlistID: UUID
    @EnvironmentObject private var playlists: PlaylistStore
    @EnvironmentObject private var catalog: CatalogStore
    @EnvironmentObject private var player: PlayerStore

    private var playlist: SavedPlaylist? { playlists.playlists.first { $0.id == playlistID } }
    private var songs: [Song] { playlist?.songIDs.compactMap(catalog.song(withID:)) ?? [] }

    var body: some View {
        List {
            Section {
                Button { player.playAll(songs) } label: { Label("Reproducir lista", systemImage: "play.fill") }
                    .disabled(!songs.contains { $0.hasPlayableSource })
            }
            Section {
                if songs.isEmpty { Text("Añade canciones desde cualquier álbum.").foregroundStyle(.secondary) }
                ForEach(songs) { song in
                    SongRow(song: song, context: songs, showArtwork: true)
                        .swipeActions { Button("Quitar", role: .destructive) { playlists.toggle(song: song, in: playlistID) } }
                }
            }
        }
        .scrollContentBackground(.hidden).background(Color.black)
        .navigationTitle(playlist?.name ?? "Lista")
    }
}
