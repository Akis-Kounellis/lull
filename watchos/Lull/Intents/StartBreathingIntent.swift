import AppIntents

/// Lets people start the breathing exercise with Siri, Shortcuts or the Action button.
struct StartBreathingIntent: AppIntent {
    static let title: LocalizedStringResource = "Start Guided Breathing"
    static let description = IntentDescription("Starts Lull's 1 minute breathing exercise.")
    static let openAppWhenRun = true

    @MainActor
    func perform() async throws -> some IntentResult {
        BreathingCoordinator.shared.isPresented = true
        return .result()
    }
}

struct LullShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartBreathingIntent(),
            phrases: [
                "Start guided breathing in \(.applicationName)",
                "Breathe with \(.applicationName)",
            ],
            shortTitle: "Guided Breathing",
            systemImageName: "wind"
        )
    }
}
