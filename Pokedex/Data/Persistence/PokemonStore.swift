import Foundation
import SwiftData

@MainActor
struct PokemonStore {
    let context: ModelContext
    static let cacheLifetime: TimeInterval = 24 * 60 * 60

    func cachedCatalog() throws -> [PokemonRecord] {
        try context.fetch(FetchDescriptor<PokemonRecord>(
            predicate: #Predicate { $0.id <= 151 }, sortBy: [SortDescriptor(\.id)]
        ))
    }

    func updateCatalog(_ pokemons: [Pokemon], at date: Date = .now) throws {
        let stored = try context.fetch(FetchDescriptor<PokemonRecord>())
        let byID = Dictionary(uniqueKeysWithValues: stored.map { ($0.id, $0) })
        for pokemon in pokemons {
            if let record = byID[pokemon.id] {
                record.name = pokemon.name
                record.typeIdentifiers = pokemon.types.map(\.rawValue).joined(separator: ",")
                record.cachedAt = date
                record.dataVersion = 1
            } else {
                context.insert(PokemonRecord(pokemon: pokemon, cachedAt: date))
            }
        }
        try context.save()
    }

    func isFavorite(id: Int) throws -> Bool {
        try record(id: id)?.isFavorite ?? false
    }

    func toggleFavorite(_ pokemon: Pokemon) throws -> Bool {
        let existing = try record(id: pokemon.id)
        let record = existing ?? PokemonRecord(pokemon: pokemon)
        if existing == nil { context.insert(record) }
        record.isFavorite.toggle()
        do { try context.save() }
        catch { context.rollback(); throw error }
        return record.isFavorite
    }

    private func record(id: Int) throws -> PokemonRecord? {
        var descriptor = FetchDescriptor<PokemonRecord>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }
}
