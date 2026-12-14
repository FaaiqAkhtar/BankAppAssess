import Foundation
import Combine

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published private(set) var state: LoadState<User> = .idle

    private let userRepository: UserRepository

    init(userRepository: UserRepository) {
        self.userRepository = userRepository
    }

    func loadIfNeeded() async {
        guard state == .idle else { return }
        await load()
    }

    func load() async {
        guard state != .loading else { return }
        state = .loading
        do {
            state = .loaded(try await userRepository.fetchCurrentUser())
        } catch is CancellationError {
            state = .idle
        } catch {
            state = .failed((error as? LocalizedError)?.errorDescription
                            ?? "Something went wrong. Please try again.")
        }
    }
}
