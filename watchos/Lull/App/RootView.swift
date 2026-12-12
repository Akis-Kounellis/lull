import SwiftUI

/// Shows the first-launch screen once, then the five main pages.
/// The main pages are a vertical page view: people move between them with the
/// Digital Crown or a swipe, and the system draws the page indicator.
struct RootView: View {
    @AppStorage("didFinishIntro") private var didFinishIntro = false
    @Environment(HealthStore.self) private var health
    @Environment(BreathingCoordinator.self) private var breathing
    @Environment(RoutineSettings.self) private var routine
    @State private var page = DemoLaunch.page
    @State private var path: [VitalKind] = DemoLaunch.vital.map { [$0] } ?? []

    var body: some View {
        @Bindable var breathing = breathing
        Group {
            if didFinishIntro {
                NavigationStack(path: $path) {
                    TabView(selection: $page) {
                        LastNightView().tag(0)
                        StagesView().tag(1)
                        VitalsView().tag(2)
                        BedtimeView().tag(3)
                        RoutineView().tag(4)
                    }
                    .tabViewStyle(.verticalPage)
                    .navigationDestination(for: VitalKind.self) { kind in
                        if let reading = health.vitals[kind] {
                            VitalDetailView(reading: reading)
                        }
                    }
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
        .onAppear {
            // Launch options used for simulator screenshots, see DemoLaunch.
            if DemoLaunch.isDemo {
                didFinishIntro = true
                if DemoLaunch.showBreathing { breathing.isPresented = true }
            }
        }
        .fullScreenCover(isPresented: $breathing.isPresented) {
            BreathingView()
        }
    }
}
