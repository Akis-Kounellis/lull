import SwiftUI

/// Shows the first-launch screen once, then the five main pages.
/// The main pages are a vertical page view: people move between them with the
/// Digital Crown or a swipe, and the system draws the page indicator.
struct RootView: View {
    @AppStorage("didFinishIntro") private var didFinishIntro = false
    @Environment(HealthStore.self) private var health
    @Environment(BreathingCoordinator.self) private var breathing
    @Environment(RoutineSettings.self) private var routine

    var body: some View {
        @Bindable var breathing = breathing
        Group {
            if didFinishIntro {
                NavigationStack {
                    TabView {
                        LastNightView()
                        StagesView()
                        VitalsView()
                        BedtimeView()
                        RoutineView()
                    }
                    .tabViewStyle(.verticalPage)
                }
                .task { await health.refresh() }
            } else {
                IntroView {
                    Task {
                        await health.requestAuthorization()
                        await ReminderScheduler.requestAuthorization()
                        ReminderScheduler.schedule(at: routine.reminderMinutes, bedtime: routine.bedtimeMinutes)
                        didFinishIntro = true
                    }
                }
            }
        }
        .fullScreenCover(isPresented: $breathing.isPresented) {
            BreathingView()
        }
    }
}
