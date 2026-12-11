import SwiftUI

extension SleepStage {
    /// System colors, so Increase Contrast adapts them automatically.
    var color: Color {
        switch self {
        case .awake: .orange
        case .rem: .cyan
        case .core: .blue
        case .deep: .indigo
        }
    }
}

extension VitalStatus {
    var color: Color {
        switch self {
        case .high, .low: .accentColor
        case .typical, .learning: .secondary
        }
    }
}

func durationText(minutes: Double) -> String {
    let total = Int(minutes.rounded())
    let h = total / 60, m = total % 60
    if h == 0 { return "\(m)m" }
    return m == 0 ? "\(h)h" : "\(h)h \(m)m"
}

/// Shown when Health has no sleep data yet.
struct NoDataView: View {
    var message = "Wear Apple Watch to sleep with Sleep tracking on. Your night appears here in the morning."
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: "moon.zzz")
                .font(.title2)
                .foregroundStyle(.tint)
                .accessibilityHidden(true)
            Text(message)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }
}
