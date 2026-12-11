import SwiftUI

/// Page 5: the app's own bedtime routine, set with the system pickers
/// (Digital Crown, VoiceOver and Switch Control work with them automatically).
struct RoutineView: View {
    @Environment(RoutineSettings.self) private var routine

    var body: some View {
        @Bindable var routine = routine
        List {
            DatePicker("Bedtime", selection: $routine.bedtimeDate, displayedComponents: .hourAndMinute)
            DatePicker("Wake Up", selection: $routine.wakeDate, displayedComponents: .hourAndMinute)
            Picker("Breathing Reminder", selection: $routine.reminderLead) {
                ForEach(RoutineSettings.reminderOptions, id: \.self) { minutes in
                    Text("\(minutes) min before").tag(minutes)
                }
            }
            Section {
                EmptyView()
            } footer: {
                Label("Sleep Focus is set in Apple's Sleep app.", systemImage: "moon")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Routine")
    }
}

#Preview {
    NavigationStack { RoutineView() }
        .environment(RoutineSettings())
}
