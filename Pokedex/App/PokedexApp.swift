import SwiftUI
import SwiftData

@main
struct PokedexApp: App {
    private let persistence = Result { try ModelContainer(for: PokemonRecord.self) }

    var body: some Scene {
        WindowGroup {
            switch persistence {
            case .success(let container):
                CatalogView().modelContainer(container)
            case .failure:
                ContentUnavailableView("Storage unavailable", systemImage: "externaldrive.badge.exclamationmark",
                                       description: Text("Unable to open local data. Please restart the app."))
            }
        }
    }
}
