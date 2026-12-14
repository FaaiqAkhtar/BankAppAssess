import Foundation
import Combine

/// Objects that live exactly as long as one logged-in session.
/// Created when the tab bar appears, released on logout, so a new login
/// never sees the previous customer's cached data.
@MainActor
final class SessionScope: ObservableObject {
    let homeViewModel: HomeViewModel
    let profileViewModel: ProfileViewModel

    init(dependencies: AppDependencies) {
        // One cached repository shared by every tab -> a single /users request.
        let sharedUsers = CachedUserRepository(base: dependencies.userRepository)
        homeViewModel = HomeViewModel(userRepository: sharedUsers,
                                      accountsProvider: dependencies.accountsProvider)
        profileViewModel = ProfileViewModel(userRepository: sharedUsers)
    }
}
