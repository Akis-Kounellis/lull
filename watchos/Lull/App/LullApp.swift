import SwiftUI
import WatchKit

@main
struct LullApp: App {
    @WKApplicationDelegateAdaptor private var appDelegate: AppDelegate
    @State private var health = HealthStore()
    @State private var routine = RoutineSettings()
    @State private var breathing = BreathingCoordinator.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(health)
                .environment(routine)
                .environment(breathing)
        }
    }
}
