import Foundation
import Combine

@MainActor
final class LoginViewModel: ObservableObject {

    // Editing a field clears its stale error.
    @Published var username = "" {
        didSet { fieldErrors.username = nil; formError = nil }
    }
    @Published var password = "" {
        didSet { fieldErrors.password = nil; formError = nil }
    }

    @Published private(set) var fieldErrors = LoginFieldErrors()
    @Published private(set) var formError: String?
    @Published private(set) var isLoading = false

    private let auth: AuthServicing
    private let validator: LoginValidator
    private let onSuccess: (AuthSession) -> Void

    init(auth: AuthServicing,
         validator: LoginValidator = LoginValidator(),
         onSuccess: @escaping (AuthSession) -> Void) {
        self.auth = auth
        self.validator = validator
        self.onSuccess = onSuccess
    }

    func login() async {
        guard !isLoading else { return }          // ignore double taps

        formError = nil
        let trimmed = username.trimmingCharacters(in: .whitespacesAndNewlines)
        fieldErrors = validator.validate(username: trimmed, password: password)
        guard fieldErrors.isValid else { return }

        isLoading = true
        defer { isLoading = false }

        do {
            let session = try await auth.login(username: trimmed, password: password)
            password = ""                          // don't keep the password around
            onSuccess(session)
        } catch {
            formError = (error as? LocalizedError)?.errorDescription
                ?? AuthError.unknown.errorDescription
        }
    }
}
