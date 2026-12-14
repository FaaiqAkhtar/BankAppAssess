import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel: LoginViewModel
    @FocusState private var focus: Field?
    @State private var isPasswordVisible = false

    private enum Field { case username, password }

    init(viewModel: LoginViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header

                field(title: "Username", error: viewModel.fieldErrors.username) {
                    TextField("Username", text: $viewModel.username)
                        .textContentType(.username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.next)
                        .focused($focus, equals: .username)
                        .onSubmit { focus = .password }
                }

                field(title: "Password", error: viewModel.fieldErrors.password) {
                    HStack {
                        Group {
                            if isPasswordVisible {
                                TextField("Password", text: $viewModel.password)
                            } else {
                                SecureField("Password", text: $viewModel.password)
                            }
                        }
                        .textContentType(.password)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.go)
                        .focused($focus, equals: .password)
                        .onSubmit(submit)

                        Button {
                            isPasswordVisible.toggle()
                        } label: {
                            Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                                .foregroundStyle(.secondary)
                        }
                        .accessibilityLabel(isPasswordVisible ? "Hide password" : "Show password")
                    }
                }

                if let message = viewModel.formError {
                    Label(message, systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .accessibilityIdentifier("login.formError")
                }

                Button(action: submit) {
                    ZStack {
                        Text("Login").opacity(viewModel.isLoading ? 0 : 1)
                        if viewModel.isLoading { ProgressView().tint(.white) }
                    }
                    .frame(maxWidth: .infinity, minHeight: 24)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(viewModel.isLoading)
                .accessibilityIdentifier("login.button")

                Text("Demo credentials: testuser / Password123")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
            .padding(24)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image("LaunchLogo").resizable().scaledToFit().frame(height: 48)
            Text("Welcome back").font(.largeTitle.bold())
            Text("Log in to your account").foregroundStyle(.secondary)
        }
        .padding(.bottom, 12)
    }

    private func field<Content: View>(title: String, error: String?,
                                      @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.subheadline.weight(.medium))
            content()
                .padding(12)
                .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(error == nil ? Color.clear : Color.red, lineWidth: 1)
                )
            if let error {
                Text(error).font(.footnote).foregroundStyle(.red)
            }
        }
    }

    private func submit() {
        focus = nil
        Task { await viewModel.login() }
    }
}
