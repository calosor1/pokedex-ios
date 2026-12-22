import SwiftUI

@main
struct PokedexApp: App {
    var body: some Scene {
        WindowGroup {
            ContentUnavailableView("Pokédex", systemImage: "sparkles")
        }
    }
}
