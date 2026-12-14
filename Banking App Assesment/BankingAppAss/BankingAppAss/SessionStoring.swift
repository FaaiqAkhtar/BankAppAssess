import Foundation

/// Abstraction over session persistence so the coordinator is unit-testable.
protocol SessionStoring {
    func hasValidSession() async -> Bool
}

/// Placeholder. A real implementation would read a token from the Keychain.
/// Kept local-only so launch never waits on the network.
struct KeychainSessionStore: SessionStoring {
    func hasValidSession() async -> Bool {
        // TODO (Task 2): read & validate token from Keychain.
        return false
    }
}
