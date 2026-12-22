import Foundation
import Observation
import SwiftData

@Observable
@MainActor
final class CatalogModel {
    var searchText = ""
    var selectedTypes: Set<PokemonType> = []
    var favoritesOnly = false
    var descending = false
    private(set) var records: [PokemonRecord] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private let repository: PokemonRepository

    init(repository: PokemonRepository? = nil) {
        self.repository = repository ?? .shared
    }

    var filteredPokemon: [Pokemon] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return records.map(\.pokemon).filter {
            (query.isEmpty || $0.name.localizedStandardContains(query) || String($0.id) == query) &&
            (!favoritesOnly || $0.isFavorite) &&
            (selectedTypes.isEmpty || !selectedTypes.isDisjoint(with: $0.types))
        }.sorted { descending ? $0.id > $1.id : $0.id < $1.id }
    }

    func load(context: ModelContext, refresh: Bool = false) async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        let store = PokemonStore(context: context)
        do {
            records = try store.cachedCatalog()
            let fresh = records.count == 151 && records.allSatisfy {
                $0.dataVersion == 1 && Date().timeIntervalSince($0.cachedAt) < PokemonStore.cacheLifetime
            }
            if fresh && !refresh { return }
            let pokemons = try await repository.catalog()
            try Task.checkCancellation()
            try store.updateCatalog(pokemons)
            records = try store.cachedCatalog()
        } catch is CancellationError {
            return
        } catch {
            errorMessage = "Unable to refresh the Pokédex. Cached Pokémon remain available."
        }
    }
}
