import Foundation

struct LoginFieldErrors: Equatable {
    var username: String?
    var password: String?
    var isValid: Bool { username == nil && password == nil }
}

/// Pure, synchronous input validation (client-side only).
struct LoginValidator {
    static let minUsernameLength = 3
    static let minPasswordLength = 8

    func validate(username: String, password: String) -> LoginFieldErrors {
        var errors = LoginFieldErrors()

        let user = username.trimmingCharacters(in: .whitespacesAndNewlines)
        if user.isEmpty {
            errors.username = "Please enter your username."
        } else if user.count < Self.minUsernameLength {
            errors.username = "Username must be at least \(Self.minUsernameLength) characters."
        }

        if password.isEmpty {
            errors.password = "Please enter your password."
        } else if password.count < Self.minPasswordLength {
            errors.password = "Password must be at least \(Self.minPasswordLength) characters."
        }
        return errors
    }
}
