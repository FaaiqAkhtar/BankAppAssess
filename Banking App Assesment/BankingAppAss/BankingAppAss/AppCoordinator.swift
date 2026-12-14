import Foundation
import Combine

/// Decides which top-level experience to show. No timers, no artificial delays:
/// the splash is dismissed as soon as the (fast, local) session check finishes.
@MainActor
final class AppCoordinator: ObservableObject {

    enum Phase: Equatable {
        case launching
        case login
        case home
    }

    @Published private(set) var phase: Phase = .launching

    private let sessionStore: SessionStoring

    init(sessionStore: SessionStoring) {
        self.sessionStore = sessionStore
    }

    /// Idempotent: safe to call from `.task` which may re-run.
    func start() async {
        guard phase == .launching else { return }
        let hasSession = await sessionStore.hasValidSession()
        phase = hasSession ? .home : .login
    }

    // Used by later tasks (Login success / Logout).
    func didLogin()  { phase = .home }
    func didLogout() { phase = .login }
}
