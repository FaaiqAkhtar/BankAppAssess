import SwiftUI

struct ProfileView: View {
    
    @ObservedObject var viewModel: ProfileViewModel
    let onLogout: () -> Void
    @State private var confirmLogout = false

    var body: some View {
        NavigationStack {
            content.navigationTitle("Profile")
        }
        .task { await viewModel.loadIfNeeded() }
        .confirmationDialog("Log out of Bank?",
                            isPresented: $confirmLogout,
                            titleVisibility: .visible) {
            Button("Log out", role: .destructive, action: onLogout)
            Button("Cancel", role: .cancel) {}
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            LoadingStateView(title: "Loading your profile…")
        case .failed(let message):
            ErrorStateView(message: message) { Task { await viewModel.load() } }
        case .loaded(let user):
            List {
                Section {
                    HStack(spacing: 16) {
                        Text(initials(for: user.name))
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                            .frame(width: 56, height: 56)
                            .background(Color.accentColor, in: Circle())
                        VStack(alignment: .leading, spacing: 2) {
                            Text(user.name).font(.headline)
                            Text("@\(user.username)").foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                    .accessibilityElement(children: .combine)
                }
                Section("Details") {
                    LabeledContent("Email", value: user.email)
                    LabeledContent("Customer ID", value: String(format: "NS%06d", user.id))
                }
                Section {
                    Button("Log out", role: .destructive) { confirmLogout = true }
                        .accessibilityIdentifier("profile.logout")
                }
            }
            .listStyle(.insetGrouped)
        }
    }

    private func initials(for name: String) -> String {
        name.split(separator: " ").prefix(2).compactMap { $0.first }.map(String.init).joined()
    }
}
