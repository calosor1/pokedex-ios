import Foundation

struct PokemonQRCode {
    static func identifier(from url: URL) throws -> String {
        let path = url.path.split(separator: "/").map(String.init)
        guard url.scheme?.lowercased() == "https",
              url.host?.lowercased() == "mapi.cegeplabs.qc.ca",
              url.user == nil, url.password == nil,
              path.count == 4, Array(path.prefix(3)) == ["pokedex", "v2", "pokemons"],
              let identifier = path.last, !identifier.isEmpty,
              identifier.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "-" }) else {
            throw APIError.invalidQRCode
        }
        return identifier
    }
}
