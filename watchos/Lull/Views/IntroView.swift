import SwiftUI

/// First launch: the only place the app shows its name and icon.
/// Continue asks for Health access (the system sheet explains which data).
struct IntroView: View {
    var onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                Image("IntroIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 56, height: 56)
                    .clipShape(Circle())
                    .accessibilityHidden(true)
                Text("Lull")
                    .font(.title2.bold())
                Text("Reads your sleep and vitals from Health. Never sends them anywhere.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Button("Continue", action: onContinue)
                    .buttonStyle(.glassProminent)
                    .handGestureShortcut(.primaryAction)
                    .padding(.top, 4)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    IntroView {}
}
