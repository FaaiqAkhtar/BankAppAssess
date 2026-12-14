import Foundation

protocol UserRepository {
    func fetchCurrentUser() async throws -> User
}

/// GET /users, then treat the first entry as the signed-in customer.
struct RemoteUserRepository: UserRepository {
    private let client: HTTPClient
    private let usersURL: URL

    init(client: HTTPClient,
         usersURL: URL = URL(string: "https://jsonplaceholder.typicode.com/users")!) {
        self.client = client
        self.usersURL = usersURL
    }

    func fetchCurrentUser() async throws -> User {
        let data = try await client.get(usersURL)
        let users: [User]
        do {
            users = try JSONDecoder().decode([User].self, from: data)
        } catch {
            throw APIError.decoding
        }
        guard let first = users.first else { throw APIError.emptyResponse }
        return first
    }
}
