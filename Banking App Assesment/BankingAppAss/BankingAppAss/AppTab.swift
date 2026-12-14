import SwiftUI

enum AppTab: Hashable, CaseIterable {
    case home, payments, cards, profile

    var title: String {
        switch self {
        case .home:     return "Home"
        case .payments: return "Payments"
        case .cards:    return "Cards"
        case .profile:  return "Profile"
        }
    }

    /// Outline symbols; iOS automatically renders the filled variant when selected.
    var symbol: String {
        switch self {
        case .home:     return "house"
        case .payments: return "arrow.left.arrow.right"
        case .cards:    return "creditcard"
        case .profile:  return "person"
        }
    }

    var label: Label<Text, Image> { Label(title, systemImage: symbol) }
}
