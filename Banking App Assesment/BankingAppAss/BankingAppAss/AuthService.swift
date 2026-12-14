import Foundation

struct AuthSession: Equatable {
    let token: String          // opaque mock token; never a password
}

enum AuthError: LocalizedError, Equatable {
    case invalidCredentials
    case unknown

    var errorDescription: String? {
        switch self {
        case .invalidCredentials: return "Incorrect username or password. Please try again."
        case .unknown:            return "Something went wrong. Please try again."
        }
    }
}

protocol AuthServicing {
    func login(username: String, password: String) async throws -> AuthSession
}
