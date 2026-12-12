import SwiftUI

/// Page 5: the app's own bedtime routine. Each row opens the system time picker
/// in a sheet (Cancel and confirm in the corners, Digital Crown to change values;
/// VoiceOver and Switch Control work with it automatically).
struct RoutineView: View {
    @Environment(RoutineSettings.self) private var routine
    @State private var editing: Field?

    enum Field: String, Identifiable {
        case bedtime = "Bedtime", wake = "Wake Up"
        var id: String { rawValue }
    }

    var body: some View {
        @Bindable var routine = routine
        List {
            row(.bedtime, value: RoutineSettings.timeText(routine.bedtimeMinutes))
            row(.wake, value: RoutineSettings.timeText(routine.wakeMinutes))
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
        .onAppear {
            if DemoLaunch.isDemo, editing == nil, let field = DemoLaunch.editField.flatMap(Field.init(rawValue:)) {
                editing = field
            }
        }
        .sheet(item: $editing) { field in
            TimeSheet(title: field.rawValue, initial: field == .bedtime ? routine.bedtimeDate : routine.wakeDate) { date in
                if field == .bedtime { routine.bedtimeDate = date } else { routine.wakeDate = date }
            }
        }
    }

    private func row(_ field: Field, value: String) -> some View {
        Button { editing = field } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(field.rawValue).font(.footnote).foregroundStyle(.secondary)
                Text(value).font(.headline).monospacedDigit()
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityHint("Changes the time")
    }
}

/// Time picker sheet: X cancels (the system adds it), the checkmark saves.
private struct TimeSheet: View {
    let title: String
    let onSet: (Date) -> Void
    @State private var date: Date
    @Environment(\.dismiss) private var dismiss

    init(title: String, initial: Date, onSet: @escaping (Date) -> Void) {
        self.title = title
        self.onSet = onSet
        _date = State(initialValue: initial)
    }

    var body: some View {
        NavigationStack {
            DatePicker(title, selection: $date, displayedComponents: .hourAndMinute)
                .labelsHidden()
                .navigationTitle(title)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button {
                            onSet(date)
                            dismiss()
                        } label: {
                            Image(systemName: "checkmark")
                        }
                        .accessibilityLabel("Set")
                    }
                }
        }
    }
}

#Preview {
    NavigationStack { RoutineView() }
        .environment(RoutineSettings())
}
