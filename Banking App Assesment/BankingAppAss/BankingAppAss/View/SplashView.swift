import SwiftUI

/// Mirrors the static launch screen pixel-for-pixel (same background, same
/// centered logo at intrinsic size) so the OS -> SwiftUI handoff is invisible.
struct SplashView: View {
    var body: some View {
        ZStack {
            Color("LaunchBackground")
            Image("LaunchLogo")
        }
        .ignoresSafeArea()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Ass Bank")
    }
}

#Preview {
    SplashView()
}
