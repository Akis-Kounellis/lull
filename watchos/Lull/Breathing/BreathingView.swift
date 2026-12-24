import SwiftUI

/// Full-screen breathing exercise, then the success state when the full minute is done.
struct BreathingView: View {
    @Environment(BreathingCoordinator.self) private var coordinator
    @Environment(RoutineSettings.self) private var routine
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var session = BreathingSession()

    var body: some View {
        NavigationStack {
            Group {
                if session.isComplete {
                    done
                } else {
                    running
                }
            }
            .navigationTitle("Breathing")
            .toolbar {
                if !session.isComplete {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            session.stop()
                            coordinator.isPresented = false
                        } label: {
                            Image(systemName: "xmark")
                        }
                        .accessibilityLabel("End breathing session")
                    }
                }
            }
        }
        .onAppear { session.start() }
        .onDisappear { session.stop() }
    }

    private var running: some View {
        VStack(spacing: 4) {
            ZStack {
                Circle().stroke(Color.gray.opacity(0.35), lineWidth: 3)
                Circle()
                    .trim(from: 0, to: session.progress)
                    .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Circle()
                    .fill(Color.accentColor)
                    // With Reduce Motion the orb stays still and fades instead of scaling.
                    .scaleEffect(reduceMotion ? 0.8 : session.orbScale)
                    .opacity(reduceMotion ? 0.45 + 0.55 * (session.orbScale - 0.5) * 2 : 1)
                    .padding(14)
                    .animation(.linear(duration: 0.1), value: session.elapsed)
            }
            .frame(width: 112, height: 112)
            .accessibilityHidden(true)

            Text(session.isInhale ? "Breathe in" : "Breathe out")
                .font(.headline)
            Text("Breath \(session.breath) of 6 · \(session.remainingSeconds / 60):\(String(format: "%02d", session.remainingSeconds % 60)) left")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }

    private var done: some View {
        ScrollView {
            VStack(spacing: 6) {
                Image(systemName: "checkmark")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.black)
                    .frame(width: 64, height: 64)
                    .background(Circle().fill(Color.accentColor))
                    .accessibilityHidden(true)
                Text("1 minute done").font(.headline)
                Text("Bedtime at \(RoutineSettings.timeText(routine.bedtimeMinutes))")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Button("Done") { coordinator.isPresented = false }
                    .buttonStyle(.glassProminent)
                    .handGestureShortcut(.primaryAction)
                    .padding(.top, 4)
            }
            .frame(maxWidth: .infinity)
        }
    }
}
