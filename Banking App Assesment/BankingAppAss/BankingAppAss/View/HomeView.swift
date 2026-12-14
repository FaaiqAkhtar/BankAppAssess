import SwiftUI

/// The view model is owned by `SessionScope`, so Home keeps its data
/// while the user switches tabs.
struct HomeView: View {
    @ObservedObject var viewModel: HomeViewModel

    var body: some View {
        NavigationStack {
            content.navigationTitle("Home")
        }
        .task { await viewModel.loadIfNeeded() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            LoadingStateView(title: "Loading your accounts…")
        case .failed(let message):
            ErrorStateView(message: message) { Task { await viewModel.load() } }
        case .loaded(let content):
            List {
                Section { welcomeCard(content.user) }
                Section("Accounts") {
                    ForEach(content.accounts) { AccountRow(account: $0) }
                }
            }
            .listStyle(.insetGrouped)
        }
    }

    private func welcomeCard(_ user: User) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Welcome back,").font(.subheadline).foregroundStyle(.secondary)
            Text(user.name).font(.title2.bold())
            Text("@\(user.username)")
            Text(user.email).foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

private struct AccountRow: View {
    let account: Account

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: account.kind.symbolName)
                .frame(width: 32)
                .foregroundStyle(.tint)
            VStack(alignment: .leading, spacing: 2) {
                Text(account.kind.rawValue).font(.headline)
                Text(account.maskedNumber).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Text(account.balance, format: .currency(code: account.currencyCode))
                .font(.headline.monospacedDigit())
                .foregroundStyle(account.balance < 0 ? .red : .primary)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}
