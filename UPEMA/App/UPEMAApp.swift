import SwiftUI

@main
struct UPEMAApp: App {
    @StateObject private var catalog = CatalogStore()
    @StateObject private var player = PlayerStore()
    @StateObject private var playlists = PlaylistStore()
    @StateObject private var favorites = FavoriteStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(catalog)
                .environmentObject(player)
                .environmentObject(playlists)
                .environmentObject(favorites)
                .preferredColorScheme(.dark)
                .tint(.upemaOrange)
        }
    }
}
