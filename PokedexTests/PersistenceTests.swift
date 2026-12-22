import Foundation
import SwiftData
import Testing
@testable import Pokedex

@MainActor
struct PersistenceTests {
    private func store() throws -> PokemonStore {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: PokemonRecord.self, configurations: configuration)
        return PokemonStore(context: ModelContext(container))
    }

    private func pokemon(id: Int = 54, name: String = "Psyduck") -> Pokemon {
        Pokemon(id: id, name: name, isFavorite: false, types: [.water])
    }

    @Test func catalogRefreshPreservesFavoritesAndAvoidsDuplicates() throws {
        let store = try store()
        try store.updateCatalog([pokemon()])
        #expect(try store.toggleFavorite(pokemon()))
        try store.updateCatalog([pokemon(name: "Psyduck updated")])
        let records = try store.cachedCatalog()
        #expect(records.count == 1)
        #expect(records.first?.name == "Psyduck updated")
        #expect(records.first?.isFavorite == true)
    }

    @Test func favoriteCanBeAddedBeforeTheCatalogLoads() throws {
        let store = try store()
        #expect(try store.toggleFavorite(pokemon()))
        #expect(try store.isFavorite(id: 54))
        #expect(try !store.toggleFavorite(pokemon()))
        #expect(try !store.isFavorite(id: 54))
    }

    @Test func laterEvolutionFavoritesDoNotExpandTheOriginalCatalog() throws {
        let store = try store()
        _ = try store.toggleFavorite(pokemon(id: 172, name: "Pichu"))
        #expect(try store.cachedCatalog().isEmpty)
        #expect(try store.isFavorite(id: 172))
    }

    @Test func filtersCombineSearchTypeFavoritesAndSort() async throws {
        let store = try store()
        let date = Date()
        let catalog = (1...151).map {
            Pokemon(id: $0, name: $0 == 54 ? "Psyduck" : "Pokémon \($0)", isFavorite: false,
                    types: $0 == 54 ? [.water] : [.normal])
        }
        try store.updateCatalog(catalog, at: date)
        _ = try store.toggleFavorite(pokemon())
        let model = CatalogModel()
        await model.load(context: store.context)
        #expect(model.filteredPokemon.count == 151)
        model.descending = true
        #expect(model.filteredPokemon.first?.id == 151)
        model.selectedTypes = [.water]
        model.favoritesOnly = true
        model.searchText = "  PSYDU  "
        #expect(model.filteredPokemon.map(\.id) == [54])
        model.searchText = "55"
        #expect(model.filteredPokemon.isEmpty)
        model.searchText = "54"
        #expect(model.filteredPokemon.map(\.id) == [54])
        #expect(model.errorMessage == nil)
    }
}
