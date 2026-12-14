import Foundation

/// Local stand-in for a real auth API. Credentials live only in memory
/// for the demo; nothing is persisted.
struct MockAuthService: AuthServicing {
    /// Simulated network latency (injectable so tests run instantly).
    var latency: Duration = .milliseconds(600)

    private let validUsername = "testuser"
    private let validPassword = "Password123"

    func login(username: String, password: String) async throws -> AuthSession {
        try await Task.sleep(for: latency)
        guard username == validUsername, password == validPassword else {
            throw AuthError.invalidCredentials
        }
        return AuthSession(token: UUID().uuidString)
    }
}
