import SwiftUI

/// Authenticated shell. Only ever created after a successful login.
struct MainTabView: View {
    @StateObject private var scope: SessionScope
    @State private var selection: AppTab = .home
    private let onLogout: () -> Void

    init(dependencies: AppDependencies, onLogout: @escaping () -> Void) {
        _scope = StateObject(wrappedValue: SessionScope(dependencies: dependencies))
        self.onLogout = onLogout
    }

    var body: some View {
        // TabView keeps each tab's view state (scroll position, nav stack)
        // alive while another tab is selected.
        TabView(selection: $selection) {
            HomeView(viewModel: scope.homeViewModel)
                .tabItem { AppTab.home.label }
                .tag(AppTab.home)

            PaymentsView()
                .tabItem { AppTab.payments.label }
                .tag(AppTab.payments)

            CardsView()
                .tabItem { AppTab.cards.label }
                .tag(AppTab.cards)

            ProfileView(viewModel: scope.profileViewModel, onLogout: onLogout)
                .tabItem { AppTab.profile.label }
                .tag(AppTab.profile)
        }
    }
}
