import Foundation

@MainActor
struct SchoolPokemonAPI {
    static let baseURL = URL(string: "https://mapi.cegeplabs.qc.ca/pokedex/v2/pokemons")!
    let client: APIClient

    func catalog() async throws -> [Pokemon] {
        let url = URL(string: "\(Self.baseURL)?limit=151&lang=en")!
        let response: CatalogResponse = try await client.get(url, timeout: 5)
        return response.results
    }

    func detail(identifier: String) async throws -> PokemonDetail {
        var components = URLComponents(url: Self.baseURL.appendingPathComponent(identifier), resolvingAgainstBaseURL: false)!
        components.queryItems = [URLQueryItem(name: "lang", value: "en")]
        let response: DetailResponse = try await client.get(components.url!, timeout: 5)
        return response.detail
    }

    struct CatalogResponse: Decodable {
        let results: [Pokemon]
    }

    struct DetailResponse: Decodable {
        let id: Int
        let name: String
        let weight: Int
        let height: Int
        let description: String
        let isFavorite: Bool
        let stats: PokemonStats
        let types: [PokemonType]
        let evolutionChain: [String]?
        let evolutions: [String]?
        let speciesName: String
        let defenses: [TypeDefense]

        enum CodingKeys: String, CodingKey {
            case id, name, weight, height, description, stats, types, evolutions, defenses
            case isFavorite = "is_favorite"
            case evolutionChain = "evolution_chain"
            case speciesName = "species_name"
        }

        var detail: PokemonDetail {
            PokemonDetail(
                pokemon: Pokemon(id: id, name: name, isFavorite: isFavorite, types: types),
                weight: weight, height: height, description: description, species: speciesName,
                stats: stats, defenses: defenses,
                evolutionChain: evolutionChain.flatMap { $0.isEmpty ? nil : $0 } ?? evolutions ?? [],
                source: .school
            )
        }
    }
}
