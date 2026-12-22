import Foundation
import SwiftData

@Model
final class PokemonRecord {
    @Attribute(.unique) var id: Int
    var name: String
    var typeIdentifiers: String
    var isFavorite: Bool
    var dataVersion: Int = 0
    var cachedAt: Date

    init(pokemon: Pokemon, cachedAt: Date = .now) {
        id = pokemon.id
        name = pokemon.name
        typeIdentifiers = pokemon.types.map(\.rawValue).joined(separator: ",")
        isFavorite = pokemon.isFavorite
        self.cachedAt = cachedAt
        dataVersion = 1
    }

    var pokemon: Pokemon {
        Pokemon(id: id, name: name, isFavorite: isFavorite, types: typeIdentifiers.split(separator: ",").compactMap { PokemonType(rawValue: String($0)) })
    }
}
