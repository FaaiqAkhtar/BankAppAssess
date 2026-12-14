import Foundation
import Combine
/// Only the fields the app needs; unknown JSON keys are ignored by Codable.
struct User: Decodable, Equatable, Identifiable {
    let id: Int
    let name: String
    let username: String
    let email: String
}
