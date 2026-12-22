import Foundation

@MainActor
final class PublicPokemonAPI {
    private let client: APIClient
    private var speciesCache: [Int: SpeciesResponse] = [:]
    private var catalogTask: Task<[Entry], Error>?

    init(client: APIClient) {
        self.client = client
    }

    private func entries() async throws -> [Entry] {
        if let catalogTask { return try await catalogTask.value }
        let client = client
        let task = Task { @MainActor in
            let entries: [Entry] = try await client.get(URL(string: "https://tyradex.app/api/v1/pokemon")!)
            return entries.filter { $0.pokedex_id > 0 }
        }
        catalogTask = task
        do { return try await task.value }
        catch { catalogTask = nil; throw error }
    }

    func catalog() async throws -> [Pokemon] {
        try await entries().filter { $0.pokedex_id <= 151 }.map { try $0.pokemon() }
    }

    func detail(identifier: String) async throws -> PokemonDetail {
        let entries = try await entries()
        guard let entry = entries.first(where: {
            String($0.pokedex_id) == identifier ||
                Self.normalized($0.name.en) == Self.normalized(identifier) ||
                Self.normalized($0.name.fr) == Self.normalized(identifier)
        }), let stats = entry.stats else { throw APIError.pokemonNotFound }

        var family = Set([entry.pokedex_id])
        var pending = [entry.pokedex_id]
        let byID = Dictionary(uniqueKeysWithValues: entries.map { ($0.pokedex_id, $0) })
        while let id = pending.popLast() {
            guard let member = byID[id] else { continue }
            for relative in (member.evolution?.pre ?? []) + (member.evolution?.next ?? []) {
                if family.insert(relative.pokedex_id).inserted { pending.append(relative.pokedex_id) }
            }
        }
        let chain = entries.filter { family.contains($0.pokedex_id) }.sorted {
            let left = $0.evolution?.pre?.count ?? 0
            let right = $1.evolution?.pre?.count ?? 0
            return left == right ? $0.pokedex_id < $1.pokedex_id : left < right
        }.map { $0.name.en.lowercased() }
        let defenses = try (entry.resistances ?? []).map {
            TypeDefense(type: try .fromFrench($0.name), multiplier: $0.multiplier)
        }
        let metadata = try await species(id: entry.pokedex_id)
        let flavor = metadata?.flavor_text_entries.first(where: { $0.language.name == "en" })?.flavor_text
        let description = flavor?.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        let genus = metadata?.genera.first(where: { $0.language.name == "en" })?.genus ?? "Pokémon"
        return PokemonDetail(
            pokemon: try entry.pokemon(), weight: Self.measurement(entry.weight), height: Self.measurement(entry.height),
            description: description ?? "A detailed description is currently unavailable.", species: genus,
            stats: PokemonStats(hp: stats.hp, attack: stats.atk, defense: stats.def,
                                specialAttack: stats.spe_atk, specialDefense: stats.spe_def, speed: stats.vit),
            defenses: defenses, evolutionChain: chain, source: .tyradex
        )
    }

    func card(identifier: String) async throws -> Pokemon {
        let entries = try await entries()
        guard let entry = entries.first(where: {
            String($0.pokedex_id) == identifier || Self.normalized($0.name.en) == Self.normalized(identifier) ||
                Self.normalized($0.name.fr) == Self.normalized(identifier)
        }) else { throw APIError.pokemonNotFound }
        return try entry.pokemon()
    }

    private func species(id: Int) async throws -> SpeciesResponse? {
        if let cached = speciesCache[id] { return cached }
        do {
            let response: SpeciesResponse = try await client.get(
                URL(string: "https://pokeapi.co/api/v2/pokemon-species/\(id)/")!, timeout: 5)
            speciesCache[id] = response
            return response
        } catch {
            try Task.checkCancellation()
            return nil
        }
    }

    private struct SpeciesResponse: Decodable {
        let flavor_text_entries: [FlavorText]
        let genera: [Genus]
    }
    private struct FlavorText: Decodable { let flavor_text: String; let language: NamedLanguage }
    private struct Genus: Decodable { let genus: String; let language: NamedLanguage }
    private struct NamedLanguage: Decodable { let name: String }

    private static func normalized(_ value: String) -> String {
        value.replacingOccurrences(of: "♀", with: "-f")
            .replacingOccurrences(of: "♂", with: "-m")
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .filter { $0.isLetter || $0.isNumber }
    }

    private static func measurement(_ value: String?) -> Int {
        let number = (value ?? "0").components(separatedBy: " ")[0].replacingOccurrences(of: ",", with: ".")
        return Int(((Double(number) ?? 0) * 10).rounded())
    }

    private struct Entry: Decodable {
        let pokedex_id: Int
        let name: Names
        let category: String
        let types: [NamedType]?
        let stats: Stats?
        let resistances: [Resistance]?
        let evolution: Evolution?
        let height: String?
        let weight: String?

        func pokemon() throws -> Pokemon {
            Pokemon(id: pokedex_id, name: name.en, isFavorite: false,
                    types: try (types ?? []).map { try .fromFrench($0.name) })
        }
    }
    private struct Names: Decodable { let fr: String; let en: String }
    private struct NamedType: Decodable { let name: String }
    private struct Stats: Decodable {
        let hp: Int; let atk: Int; let def: Int; let spe_atk: Int; let spe_def: Int; let vit: Int
    }
    private struct Resistance: Decodable { let name: String; let multiplier: Double }
    private struct Evolution: Decodable { let pre: [Relative]?; let next: [Relative]? }
    private struct Relative: Decodable { let pokedex_id: Int }
}
