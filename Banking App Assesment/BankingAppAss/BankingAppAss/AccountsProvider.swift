import Foundation

/// JSONPlaceholder has no banking data, so accounts are mocked locally.
/// Behind a protocol so a real accounts API can replace it later.
protocol AccountsProviding {
    func accounts(for user: User) -> [Account]
}

struct MockAccountsProvider: AccountsProviding {
    func accounts(for user: User) -> [Account] {
        [
            Account(id: "chk-1", kind: .checking,   last4: "4821", balance: 2_450.75,  currencyCode: "USD"),
            Account(id: "sav-1", kind: .savings,    last4: "9034", balance: 12_800.00, currencyCode: "USD"),
            Account(id: "cc-1",  kind: .creditCard, last4: "1177", balance: -386.20,   currencyCode: "USD")
        ]
    }
}
