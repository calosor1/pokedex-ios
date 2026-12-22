import Foundation
import Observation

@Observable
@MainActor
final class DetailModel {
    private(set) var detail: PokemonDetail?
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private let repository: PokemonRepository

    init(repository: PokemonRepository? = nil) {
        self.repository = repository ?? .shared
    }

    func load(id: Int) async {
        isLoading = true
        detail = nil
        errorMessage = nil
        defer { isLoading = false }
        do {
            let detail = try await repository.detail(identifier: String(id))
            try Task.checkCancellation()
            self.detail = detail
        } catch is CancellationError {
            return
        } catch {
            errorMessage = "Unable to load this Pokémon. Check your connection and try again."
        }
    }
}
