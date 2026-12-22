import Foundation

struct Pokemon: Identifiable, Codable, Hashable {
    let id: Int
    let name: String
    let isFavorite: Bool
    let types: [PokemonType]

    var number: String { String(format: "#%03d", id) }
    var imageURL: URL? {
        URL(string: String(format: "https://assets.pokemon.com/assets/cms2/img/pokedex/detail/%03d.png", id))
    }

    enum CodingKeys: String, CodingKey {
        case id, name, types
        case isFavorite = "is_favorite"
    }
}

struct PokemonDetail: Identifiable {
    let pokemon: Pokemon
    let weight: Int
    let height: Int
    let description: String
    let species: String
    let stats: PokemonStats
    let defenses: [TypeDefense]
    let evolutionChain: [String]
    let source: DataSource

    var id: Int { pokemon.id }
    var heightLabel: String { String(format: "%.1f m", Double(height) / 10) }
    var weightLabel: String { String(format: "%.1f kg", Double(weight) / 10) }
}

struct PokemonStats: Codable, Equatable {
    let hp: Int
    let attack: Int
    let defense: Int
    let specialAttack: Int
    let specialDefense: Int
    let speed: Int

    enum CodingKeys: String, CodingKey {
        case hp, attack, defense, speed
        case specialAttack = "special_attack"
        case specialDefense = "special_defense"
    }
}

struct TypeDefense: Codable, Equatable {
    let type: PokemonType
    let multiplier: Double
}

enum DataSource {
    case school, tyradex
}
