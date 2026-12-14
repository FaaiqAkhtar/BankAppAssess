import Foundation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {

    struct Content: Equatable {
        let user: User
        let accounts: [Account]
    }

    typealias State = LoadState<Content>

    @Published private(set) var state: State = .idle

    private let userRepository: UserRepository
    private let accountsProvider: AccountsProviding

    init(userRepository: UserRepository, accountsProvider: AccountsProviding) {
        self.userRepository = userRepository
        self.accountsProvider = accountsProvider
    }

    /// Called every time the tab appears: only fetches the first time.
    func loadIfNeeded() async {
        guard state == .idle else { return }
        await load()
    }

    /// Also used by the Retry button.
    func load() async {
        guard state != .loading else { return }
        state = .loading
        do {
            let user = try await userRepository.fetchCurrentUser()
            state = .loaded(.init(user: user, accounts: accountsProvider.accounts(for: user)))
        } catch is CancellationError {
            state = .idle
        } catch {
            state = .failed((error as? LocalizedError)?.errorDescription
                            ?? "Something went wrong. Please try again.")
        }
    }
}
