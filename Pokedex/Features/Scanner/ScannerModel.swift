import Foundation
import Observation

@Observable
@MainActor
final class ScannerModel {
    private(set) var detail: PokemonDetail?
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private let repository: PokemonRepository

    init(repository: PokemonRepository? = nil) {
        self.repository = repository ?? .shared
    }

    func scan(_ value: String) async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        detail = nil
        defer { isLoading = false }
        do {
            let detail = try await repository.scannedPokemon(value.trimmingCharacters(in: .whitespacesAndNewlines))
            try Task.checkCancellation()
            self.detail = detail
        } catch is CancellationError {
            return
        } catch {
            errorMessage = (error as? APIError)?.localizedDescription ?? "Unable to load this Pokémon. Please try again."
        }
    }

    func reset() {
        detail = nil
        errorMessage = nil
    }
}
