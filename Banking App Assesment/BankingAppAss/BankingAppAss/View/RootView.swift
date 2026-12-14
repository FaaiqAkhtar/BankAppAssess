import SwiftUI

struct RootView: View {
    
    @EnvironmentObject private var coordinator: AppCoordinator
    
    let dependencies: AppDependencies

    var body: some View {
        ZStack {
            switch coordinator.phase {
            case .launching:
                SplashView().transition(.opacity)

            case .login:
                LoginView(viewModel: LoginViewModel(auth: dependencies.authService) { _ in
                    coordinator.didLogin()
                })
                .transition(.opacity)

            case .home:   // "home" = authenticated; tabs exist only in this phase
                MainTabView(dependencies: dependencies,
                            onLogout: { coordinator.didLogout() })
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: coordinator.phase)
        .task { await coordinator.start() }
    }
}
