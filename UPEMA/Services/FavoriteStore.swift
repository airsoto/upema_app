import Foundation

@MainActor
final class FavoriteStore: ObservableObject {
    @Published private(set) var songIDs: Set<String>
    @Published private(set) var albumIDs: Set<String>

    private let defaults: UserDefaults
    private let songKey = "upema.favoriteSongs.v1"
    private let albumKey = "upema.favoriteAlbums.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        songIDs = Set(defaults.stringArray(forKey: songKey) ?? [])
        albumIDs = Set(defaults.stringArray(forKey: albumKey) ?? [])
    }

    func contains(_ song: Song) -> Bool {
        songIDs.contains(song.id)
    }

    func contains(_ album: Album) -> Bool {
        albumIDs.contains(album.id)
    }

    func toggle(_ song: Song) {
        if songIDs.contains(song.id) {
            songIDs.remove(song.id)
        } else {
            songIDs.insert(song.id)
        }
        save()
    }

    func toggle(_ album: Album) {
        if albumIDs.contains(album.id) {
            albumIDs.remove(album.id)
        } else {
            albumIDs.insert(album.id)
        }
        save()
    }

    private func save() {
        defaults.set(songIDs.sorted(), forKey: songKey)
        defaults.set(albumIDs.sorted(), forKey: albumKey)
    }
}
