import Foundation

@MainActor
struct AuthenticationService {
    let client: APIClient

    func login(username: String, password: String) async throws -> Bool {
        var request = URLRequest(url: URL(string: "https://mapi.cegeplabs.qc.ca/auth/v1/login")!)
        request.httpMethod = "POST"
        request.timeoutInterval = 10
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(LoginRequest(username: username, password: password))
        let (_, response) = try await client.response(for: request)
        switch response.statusCode {
        case 200: return true
        case 401, 403: return false
        default: throw APIError.serverUnavailable
        }
    }

    private struct LoginRequest: Encodable {
        let username: String
        let password: String
    }
}
