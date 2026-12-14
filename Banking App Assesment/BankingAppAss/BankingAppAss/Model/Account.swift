import Foundation

struct Account: Equatable, Identifiable {
    enum Kind: String, Equatable {
        case checking = "Checking"
        case savings = "Savings"
        case creditCard = "Credit Card"

        var symbolName: String {
            switch self {
            case .checking:   return "creditcard"
            case .savings:    return "banknote"
            case .creditCard: return "creditcard.fill"
            }
        }
    }

    let id: String
    let kind: Kind
    /// Only the last 4 digits are ever held in the app.
    let last4: String
    let balance: Decimal
    let currencyCode: String

    var maskedNumber: String { "•••• \(last4)" }
}
