import SwiftUI

/// Page 4: tonight's bedtime and the one primary action, Guided Breathing.
struct BedtimeView: View {
    @Environment(RoutineSettings.self) private var routine
    @Environment(BreathingCoordinator.self) private var breathing

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                Text(RoutineSettings.timeText(routine.bedtimeMinutes))
                    .font(.system(.title, design: .rounded).weight(.bold))
                    .monospacedDigit()
                    .accessibilityLabel("Bedtime \(RoutineSettings.timeText(routine.bedtimeMinutes))")

                Label {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Reminder at \(RoutineSettings.timeText(routine.reminderMinutes))")
                        Text("\(routine.reminderLead) min before bedtime")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                } icon: {
                    Image(systemName: "bell").foregroundStyle(.tint)
                }
                .accessibilityElement(children: .combine)

                Divider().padding(.top, 2)
                LabeledContent("Wake Up", value: RoutineSettings.timeText(routine.wakeMinutes))
                LabeledContent("Time in Bed", value: RoutineSettings.durationText(routine.timeInBedMinutes))

                Button {
                    breathing.isPresented = true
                } label: {
                    VStack(spacing: 0) {
                        Text("Guided Breathing").font(.headline)
                        Text("1 min · before bed").font(.footnote)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glassProminent)
                .handGestureShortcut(.primaryAction)
                .accessibilityHint("Starts a 1 minute breathing exercise")
                .padding(.top, 6)
            }
        }
        .navigationTitle("Bedtime")
    }
}

#Preview {
    NavigationStack { BedtimeView() }
        .environment(RoutineSettings())
        .environment(BreathingCoordinator.shared)
}
