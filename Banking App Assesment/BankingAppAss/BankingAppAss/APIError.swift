import Foundation

enum APIError: LocalizedError, Equatable {
    case network(URLError)
    case invalidResponse
    case badStatus(Int)
    case decoding
    case emptyResponse

    /// Customer-facing copy (no technical jargon).
    var errorDescription: String? {
        switch self {
        case .network:
            return "We can't reach the server. Check your connection and try again."
        case .badStatus(let code):
            return "The server returned an error (\(code)). Please try again."
        case .invalidResponse, .decoding, .emptyResponse:
            return "We couldn't load your profile. Please try again."
        }
    }
}
