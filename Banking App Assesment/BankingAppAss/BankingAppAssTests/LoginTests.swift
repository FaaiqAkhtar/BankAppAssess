import XCTest
@testable import BankingAppAss

// MARK: - Validator
final class LoginValidatorTests: XCTestCase {
    private let sut = LoginValidator()

    func test_emptyFields_returnRequiredErrors() {
        let e = sut.validate(username: "  ", password: "")
        XCTAssertNotNil(e.username)
        XCTAssertNotNil(e.password)
        XCTAssertFalse(e.isValid)
    }

    func test_shortUsername_isInvalid() {
        XCTAssertNotNil(sut.validate(username: "ab", password: "Password123").username)
    }

    func test_shortPassword_isInvalid() {
        XCTAssertNotNil(sut.validate(username: "testuser", password: "short").password)
    }

    func test_validInput_hasNoErrors() {
        XCTAssertTrue(sut.validate(username: "testuser", password: "Password123").isValid)
    }
}

// MARK: - Mock auth
final class MockAuthServiceTests: XCTestCase {
    private let sut = MockAuthService(latency: .zero)

    func test_validCredentials_returnsSession() async throws {
        let session = try await sut.login(username: "testuser", password: "Password123")
        XCTAssertFalse(session.token.isEmpty)
    }

    func test_wrongPassword_throwsInvalidCredentials() async {
        do {
            _ = try await sut.login(username: "testuser", password: "wrongpass1")
            XCTFail("Expected failure")
        } catch {
            XCTAssertEqual(error as? AuthError, .invalidCredentials)
        }
    }
}

// MARK: - ViewModel
private struct StubAuth: AuthServicing {
    var result: Result<AuthSession, AuthError>
    func login(username: String, password: String) async throws -> AuthSession {
        try result.get()
    }
}

@MainActor
final class LoginViewModelTests: XCTestCase {

    func test_invalidInput_setsFieldErrors_andSkipsAuth() async {
        var succeeded = false
        let sut = LoginViewModel(auth: StubAuth(result: .success(.init(token: "t")))) { _ in succeeded = true }
        await sut.login()
        XCTAssertFalse(sut.fieldErrors.isValid)
        XCTAssertFalse(succeeded)
    }

    func test_success_callsOnSuccess_andClearsPassword() async {
        var received: AuthSession?
        let sut = LoginViewModel(auth: StubAuth(result: .success(.init(token: "abc")))) { received = $0 }
        sut.username = "testuser"; sut.password = "Password123"
        await sut.login()
        XCTAssertEqual(received?.token, "abc")
        XCTAssertEqual(sut.password, "")
        XCTAssertNil(sut.formError)
    }

    func test_failure_setsFormError_andKeepsUserOnScreen() async {
        var succeeded = false
        let sut = LoginViewModel(auth: StubAuth(result: .failure(.invalidCredentials))) { _ in succeeded = true }
        sut.username = "testuser"; sut.password = "Wrongpass1"
        await sut.login()
        XCTAssertEqual(sut.formError, AuthError.invalidCredentials.errorDescription)
        XCTAssertFalse(succeeded)
        XCTAssertFalse(sut.isLoading)
    }

}
