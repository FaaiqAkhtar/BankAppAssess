# My Bank (iOS)

A simplified retail banking app built with SwiftUI to demonstrate architecture, testability and clean code. Not production banking software.

**Flow:** Launch → Login → tabs (Home · Payments · Cards · Profile)
**Mock login:** `testuser` / `Password123`

## Architecture
SwiftUI + **MVVM**, with protocol-based dependency injection and a small `AppCoordinator` that decides which top-level screen to show (launching / login / authenticated).

```
App/        entry point, coordinator, RootView, tab bar, DI container
Core/       networking (HTTPClient, APIError), auth protocol, LoadState, shared UI
Features/   Splash, Login, Home, Profile, Payments, Cards (View + ViewModel + data)
```

Data flow: `View → ViewModel → Repository/Service (protocol) → HTTPClient / Mock`

## Libraries
None. Apple frameworks only (SwiftUI, Foundation, XCTest). XcodeGen is used only to generate the project file.

## Key decisions
- **Launch:** static OS launch screen (`UILaunchScreen`) handed off to a matching `SplashView`; no timers or artificial delay.
- **Protocols at boundaries** (`AuthServicing`, `UserRepository`, `AccountsProviding`, `HTTPClient`) so mocks can be swapped for real services and tests stay simple.
- **One `LoadState`** (idle / loading / loaded / failed) for every data screen: consistent loading and error + Retry handling.
- **No repeat API calls:** `CachedUserRepository` caches the user per session and shares an in-flight request between Home and Profile. It is discarded on logout.
- **Security:** passwords are never stored or logged; only the last 4 digits of an account number are kept; balances use `Decimal`.
- **API:** `GET https://jsonplaceholder.typicode.com/users` (first user = signed-in customer). Accounts are mocked locally.

## Build & run
Requires macOS, Xcode 15+, iOS 16+.
```bash
brew install xcodegen && xcodegen generate   # creates NorthStarBank.xcodeproj
open BankingAppAss.xcodeproj                 # ⌘R run, ⌘U run tests
```
36 unit tests (validation, auth, API decoding/errors, view models, caching, routing). No real network used.

## Limitations
- Auth is mocked and sessions are not persisted (always starts at Login).
- Account data is static; Payments and Cards are placeholders.
- No pull-to-refresh, offline support, localisation, biometrics or UI tests.
- iPhone, portrait only.
