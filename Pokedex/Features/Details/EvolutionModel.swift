import Foundation
import Observation

@Observable
@MainActor
final class EvolutionModel {
    private(set) var pokemons: [Pokemon] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private let repository: PokemonRepository

    init(repository: PokemonRepository? = nil) {
        self.repository = repository ?? .shared
    }

    func load(detail: PokemonDetail) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let pokemons = try await repository.evolutions(for: detail)
            try Task.checkCancellation()
            self.pokemons = pokemons
        } catch is CancellationError {
            return
        } catch {
            errorMessage = "Unable to load the evolution family."
        }
    }
}
