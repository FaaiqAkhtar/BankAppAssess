import Foundation

/// Decorator: Home and Profile both need the customer, but the network is hit once.
/// - Successful result is cached for the lifetime of this instance (= one login session).
/// - Concurrent callers share the same in-flight request.
/// - Failures are NOT cached, so Retry performs a fresh request.
actor CachedUserRepository: UserRepository {
    private let base: UserRepository
    private var cachedUser: User?
    private var inFlight: Task<User, Error>?

    init(base: UserRepository) {
        self.base = base
    }

    func fetchCurrentUser() async throws -> User {
        if let cachedUser { return cachedUser }
        if let inFlight { return try await inFlight.value }

        let task = Task { try await base.fetchCurrentUser() }
        inFlight = task
        defer { inFlight = nil }

        let user = try await task.value
        cachedUser = user
        return user
    }
}
