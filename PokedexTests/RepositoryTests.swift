import Foundation
import Testing
@testable import Pokedex

@Suite(.serialized)
@MainActor
struct RepositoryTests {
    private func client(handler: @escaping (URLRequest) throws -> (HTTPURLResponse, Data)) -> APIClient {
        StubURLProtocol.handler = handler
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return APIClient(session: URLSession(configuration: configuration))
    }

    private func fixture() throws -> Data {
        let bundle = Bundle(for: FixtureBundle.self)
        let url = try #require(bundle.url(forResource: "public-catalog", withExtension: "json") ??
                               bundle.url(forResource: "public-catalog", withExtension: "json", subdirectory: "Fixtures"))
        return try Data(contentsOf: url)
    }

    private func publicRepository() throws -> PokemonRepository {
        let data = try fixture()
        return PokemonRepository(client: client { request in
            let url = request.url!
            return (HTTPURLResponse(url: url, statusCode: url.host == "tyradex.app" ? 200 : 503,
                                    httpVersion: nil, headerFields: nil)!, data)
        })
    }

    @Test func schoolCatalogDecodesWithoutFallback() async throws {
        let client = client { request in
            #expect(request.url?.host == "mapi.cegeplabs.qc.ca")
            return (HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!,
                    Data(#"{"results":[{"id":54,"name":"Psyduck","is_favorite":true,"types":["water"]}]}"#.utf8))
        }
        let catalog = try await PokemonRepository(client: client).catalog()
        #expect(catalog.map(\.id) == [54])
        #expect(catalog.first?.isFavorite == true)
        #expect(catalog.first?.types == [.water])
    }

    @Test func serverFailureFallsBackToEnglishData() async throws {
        let detail = try await publicRepository().detail(identifier: "54")
        #expect(detail.pokemon.name == "Psyduck")
        #expect(detail.pokemon.types == [.water])
        #expect(detail.heightLabel == "0.8 m")
        #expect(detail.weightLabel == "19.6 kg")
        #expect(detail.source == .tyradex)
        #expect(detail.stats.hp == 50)
        #expect(detail.defenses.contains { $0.type == .grass && $0.multiplier == 2 })
    }

    @Test func publicCatalogOmitsMissingNoAndLaterGenerations() async throws {
        let catalog = try await publicRepository().catalog()
        #expect(!catalog.isEmpty)
        #expect(catalog.allSatisfy { (1...151).contains($0.id) })
    }

    @Test(arguments: [(54, [54, 55]), (55, [54, 55]), (1, [1, 2, 3]), (3, [1, 2, 3]),
                      (25, [172, 25, 26]), (132, [132]), (133, [133, 134, 135, 136, 196, 197, 470, 471, 700])])
    func evolutionFamiliesKeepStageOrder(id: Int, expected: [Int]) async throws {
        let repository = try publicRepository()
        let detail = try await repository.detail(identifier: String(id))
        let evolutions = try await repository.evolutions(for: detail)
        #expect(evolutions.map(\.id) == expected)
    }

    @Test(arguments: ["psyduck", "Psyduck", "54"])
    func publicIdentifiersResolve(identifier: String) async throws {
        let detail = try await publicRepository().detail(identifier: identifier)
        #expect(detail.id == 54)
    }

    @Test func invalidPublicIdentifierThrows() async throws {
        await #expect(throws: APIError.pokemonNotFound) {
            _ = try await publicRepository().detail(identifier: "not-a-pokemon")
        }
    }

    @Test func failedCatalogRequestCanBeRetried() async throws {
        let data = try fixture()
        let apiClient = client { request in
            (HTTPURLResponse(url: request.url!, statusCode: 503, httpVersion: nil, headerFields: nil)!, Data())
        }
        let repository = PokemonRepository(client: apiClient)
        await #expect(throws: (any Error).self) { _ = try await repository.catalog() }
        StubURLProtocol.handler = { request in
            (HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!, data)
        }
        let catalog = try await repository.catalog()
        #expect(!catalog.isEmpty)
    }

    @Test func directQRCodeUsesFallback() async throws {
        let detail = try await publicRepository().scannedPokemon("https://mapi.cegeplabs.qc.ca/pokedex/v2/pokemons/psyduck")
        #expect(detail.id == 54)
    }

    @Test(arguments: [200, 401, 403])
    func authenticationHandlesExpectedStatuses(status: Int) async throws {
        let apiClient = client { request in
            #expect(request.httpMethod == "POST")
            #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
            return (HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!, Data())
        }
        let result = try await AuthenticationService(client: apiClient).login(username: "test", password: "test")
        #expect(result == (status == 200))
    }

    @Test func transportErrorsFallBackToPublicData() async throws {
        let data = try fixture()
        let apiClient = client { request in
            if request.url?.host == "mapi.cegeplabs.qc.ca" { throw URLError(.notConnectedToInternet) }
            return (HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!, data)
        }
        let detail = try await PokemonRepository(client: apiClient).detail(identifier: "54")
        #expect(detail.pokemon.name == "Psyduck")
    }

    @Test func shortenedQRCodeMustResolveToCoursePokemon() async throws {
        let data = try fixture()
        let apiClient = client { request in
            if request.url?.host == "qrto.org" {
                return (HTTPURLResponse(url: URL(string: "https://mapi.cegeplabs.qc.ca/pokedex/v2/pokemons/54")!,
                                        statusCode: 200, httpVersion: nil, headerFields: nil)!, Data())
            }
            return (HTTPURLResponse(url: request.url!, statusCode: request.url?.host == "tyradex.app" ? 200 : 503,
                                    httpVersion: nil, headerFields: nil)!, data)
        }
        let detail = try await PokemonRepository(client: apiClient).scannedPokemon("https://qrto.org/example")
        #expect(detail.id == 54)
    }

    @Test func unexpectedShortenedDestinationIsRejected() async throws {
        let apiClient = client { _ in
            (HTTPURLResponse(url: URL(string: "https://example.com/54")!, statusCode: 200,
                             httpVersion: nil, headerFields: nil)!, Data())
        }
        await #expect(throws: APIError.invalidQRCode) {
            _ = try await PokemonRepository(client: apiClient).scannedPokemon("https://qrto.org/example")
        }
    }

    @Test func scannerFailureClearsPreviousResult() async throws {
        let model = ScannerModel(repository: try publicRepository())
        await model.scan("https://mapi.cegeplabs.qc.ca/pokedex/v2/pokemons/54")
        #expect(model.detail?.id == 54)
        await model.scan("not a QR URL")
        #expect(model.detail == nil)
        #expect(model.errorMessage != nil)
        #expect(!model.isLoading)
    }

    @Test func publicDetailsIncludeEnglishDescriptionAndSpecies() async throws {
        let catalog = try fixture()
        let bundle = Bundle(for: FixtureBundle.self)
        let url = try #require(bundle.url(forResource: "species", withExtension: "json") ??
                               bundle.url(forResource: "species", withExtension: "json", subdirectory: "Fixtures"))
        let metadata = try Data(contentsOf: url)
        let apiClient = client { request in
            let host = request.url!.host
            return (HTTPURLResponse(url: request.url!, statusCode: host == "mapi.cegeplabs.qc.ca" ? 503 : 200,
                                    httpVersion: nil, headerFields: nil)!, host == "pokeapi.co" ? metadata : catalog)
        }
        let detail = try await PokemonRepository(client: apiClient).detail(identifier: "54")
        #expect(detail.pokemon.name == "Psyduck")
        #expect(detail.species == "Duck Pokémon")
        #expect(!detail.description.contains("unavailable"))
        #expect(!detail.description.contains("\n"))
    }

    @Test func missingFlavorDescriptionPreservesCoreData() async throws {
        let detail = try await publicRepository().detail(identifier: "54")
        #expect(detail.pokemon.name == "Psyduck")
        #expect(detail.description.contains("unavailable"))
        #expect(detail.stats.hp == 50)
    }

    @Test func authenticationServerFailureThrows() async throws {
        let apiClient = client { request in
            (HTTPURLResponse(url: request.url!, statusCode: 503, httpVersion: nil, headerFields: nil)!, Data())
        }
        await #expect(throws: APIError.serverUnavailable) {
            _ = try await AuthenticationService(client: apiClient).login(username: "test", password: "test")
        }
    }
}

private final class FixtureBundle: NSObject {}
