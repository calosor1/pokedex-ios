import Foundation

enum PokemonType: String, CaseIterable, Codable, Identifiable {
    case bug, dark, dragon, electric, fairy, fighting, fire, flying, ghost
    case grass, ground, ice, normal, poison, psychic, rock, steel, water

    var id: String { rawValue }

    var name: String { rawValue.capitalized }

    private var frenchName: String {
        switch self {
        case .bug: "Insecte"
        case .dark: "Ténèbres"
        case .dragon: "Dragon"
        case .electric: "Électrik"
        case .fairy: "Fée"
        case .fighting: "Combat"
        case .fire: "Feu"
        case .flying: "Vol"
        case .ghost: "Spectre"
        case .grass: "Plante"
        case .ground: "Sol"
        case .ice: "Glace"
        case .normal: "Normal"
        case .poison: "Poison"
        case .psychic: "Psy"
        case .rock: "Roche"
        case .steel: "Acier"
        case .water: "Eau"
        }
    }

    static func fromFrench(_ name: String) throws -> Self {
        guard let type = allCases.first(where: { $0.frenchName == name }) else {
            throw APIError.invalidData
        }
        return type
    }
}
