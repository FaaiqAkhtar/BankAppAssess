import Foundation

/// Thin transport abstraction: easy to stub in tests, easy to extend later
/// (auth headers, retry, logging) without touching repositories.
protocol HTTPClient {
    func get(_ url: URL) async throws -> Data
}

struct URLSessionHTTPClient: HTTPClient {
    private let session: URLSession
    private let timeout: TimeInterval

    init(session: URLSession = .shared, timeout: TimeInterval = 15) {
        self.session = session
        self.timeout = timeout
    }

    func get(_ url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.timeoutInterval = timeout
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
            guard (200..<300).contains(http.statusCode) else { throw APIError.badStatus(http.statusCode) }
            return data
        } catch let error as URLError {
            // A cancelled request (e.g. view went away) is not a user-facing failure.
            if error.code == .cancelled { throw CancellationError() }
            throw APIError.network(error)
        }
    }
}
