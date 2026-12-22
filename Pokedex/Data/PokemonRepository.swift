import Foundation

@MainActor
final class PokemonRepository {
    static let shared = PokemonRepository()
    private let client: APIClient
    private let school: SchoolPokemonAPI
    private let publicAPI: PublicPokemonAPI
    private var retrySchoolAfter = Date.distantPast

    init(client: APIClient? = nil) {
        let client = client ?? APIClient()
        self.client = client
        school = SchoolPokemonAPI(client: client)
        publicAPI = PublicPokemonAPI(client: client)
    }

    func catalog() async throws -> [Pokemon] {
        do {
            try checkSchoolAvailability()
            return try await school.catalog()
        } catch {
            try Task.checkCancellation()
            retrySchoolAfter = Date().addingTimeInterval(60)
            return try await publicAPI.catalog()
        }
    }

    func detail(identifier: String) async throws -> PokemonDetail {
        do {
            try checkSchoolAvailability()
            return try await school.detail(identifier: identifier)
        } catch {
            try Task.checkCancellation()
            retrySchoolAfter = Date().addingTimeInterval(60)
            return try await publicAPI.detail(identifier: identifier)
        }
    }

    func evolutions(for detail: PokemonDetail) async throws -> [Pokemon] {
        var pokemons: [Pokemon] = []
        for identifier in detail.evolutionChain {
            try Task.checkCancellation()
            let name = URL(string: identifier)?.lastPathComponent ?? identifier
            let pokemon: Pokemon
            if Date() < retrySchoolAfter { pokemon = try await publicAPI.card(identifier: name) }
            else { pokemon = try await self.detail(identifier: name).pokemon }
            if !pokemons.contains(where: { $0.id == pokemon.id }) { pokemons.append(pokemon) }
        }
        if !pokemons.contains(where: { $0.id == detail.id }) { pokemons.append(detail.pokemon) }
        return pokemons
    }

    private func checkSchoolAvailability() throws {
        guard Date() >= retrySchoolAfter else { throw APIError.serverUnavailable }
    }
}
