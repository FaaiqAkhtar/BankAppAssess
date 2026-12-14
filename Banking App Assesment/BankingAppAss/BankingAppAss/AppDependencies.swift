import Foundation

/// Single place that owns concrete dependencies; views receive protocols.
struct AppDependencies {
    let authService: AuthServicing
    let userRepository: UserRepository
    let accountsProvider: AccountsProviding

    static let live: AppDependencies = {
        let client = URLSessionHTTPClient()
        return AppDependencies(authService: MockAuthService(),
                               userRepository: RemoteUserRepository(client: client),
                               accountsProvider: MockAccountsProvider())
    }()
}
