import Foundation
import Testing
@testable import Pokedex

struct QRCodeTests {
    @Test(arguments: ["54", "charmander", "mr-mime"])
    func recognizesCoursePokemonLinks(identifier: String) throws {
        let url = try #require(URL(string: "https://mapi.cegeplabs.qc.ca/pokedex/v2/pokemons/\(identifier)?lang=fr"))
        #expect(try PokemonQRCode.identifier(from: url) == identifier)
    }

    @Test(arguments: [
        "http://mapi.cegeplabs.qc.ca/pokedex/v2/pokemons/54",
        "https://example.com/pokedex/v2/pokemons/54",
        "https://mapi.cegeplabs.qc.ca.example.com/pokedex/v2/pokemons/54",
        "https://user:password@mapi.cegeplabs.qc.ca/pokedex/v2/pokemons/54",
        "https://mapi.cegeplabs.qc.ca/auth/v1/login",
        "https://mapi.cegeplabs.qc.ca/pokedex/v2/pokemons/54/extra"
    ])
    func rejectsUnrecognizedDestinations(value: String) throws {
        let url = try #require(URL(string: value))
        #expect(throws: APIError.invalidQRCode) { try PokemonQRCode.identifier(from: url) }
    }
}
