import Foundation

@MainActor
final class APIClient {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func response(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let (data, response) = try await session.data(for: request)
        guard let response = response as? HTTPURLResponse else { throw APIError.invalidData }
        return (data, response)
    }

    func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let (data, response) = try await response(for: request)
        guard (200..<300).contains(response.statusCode) else { throw APIError.serverUnavailable }
        return (data, response)
    }

    func get<T: Decodable>(_ url: URL, timeout: TimeInterval = 20) async throws -> T {
        var request = URLRequest(url: url)
        request.timeoutInterval = timeout
        let (data, _) = try await data(for: request)
        return try JSONDecoder().decode(T.self, from: data)
    }
}

enum APIError: LocalizedError {
    case serverUnavailable, invalidData, pokemonNotFound, invalidQRCode

    var errorDescription: String? {
        switch self {
        case .serverUnavailable: "The service is unavailable. Please try again shortly."
        case .invalidData: "The server returned invalid data."
        case .pokemonNotFound: "This Pokémon could not be found."
        case .invalidQRCode: "This QR code does not contain a supported Pokémon link."
        }
    }
}
