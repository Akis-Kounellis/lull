import Foundation
import Observation
import SwiftUI
import WatchKit

/// Presents the breathing exercise from anywhere: the Bedtime button,
/// the reminder notification, Siri or the Action button.
@MainActor
@Observable
final class BreathingCoordinator {
    static let shared = BreathingCoordinator()
    var isPresented = false
}

/// One minute of guided breathing: 6 breaths of 4 s in and 6 s out.
/// A mindfulness runtime session keeps the screen and haptics going, and each
/// phase change plays a haptic so it works with eyes closed and with VoiceOver.
@MainActor
@Observable
final class BreathingSession: NSObject, WKExtendedRuntimeSessionDelegate {
    static let duration: TimeInterval = 60
    static let cycle: TimeInterval = 10
    static let inhale: TimeInterval = 4

    private(set) var elapsed: TimeInterval = 0
    private(set) var isComplete = false

    @ObservationIgnored private var runtime: WKExtendedRuntimeSession?
    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private var startDate: Date?
    @ObservationIgnored private var lastInhale: Bool?

    var isInhale: Bool { elapsed.truncatingRemainder(dividingBy: Self.cycle) < Self.inhale }
    var breath: Int { min(6, Int(elapsed / Self.cycle) + 1) }
    var remainingSeconds: Int { max(0, Int((Self.duration - elapsed).rounded(.up))) }
    var progress: Double { elapsed / Self.duration }

    /// 0.5 at full exhale, 1 at full inhale.
    var orbScale: Double {
        let t = elapsed.truncatingRemainder(dividingBy: Self.cycle)
        let ease = { (x: Double) in 0.5 - 0.5 * cos(.pi * x) }
        if t < Self.inhale { return 0.5 + 0.5 * ease(t / Self.inhale) }
        return 1 - 0.5 * ease((t - Self.inhale) / (Self.cycle - Self.inhale))
    }

    func start() {
        guard startDate == nil else { return }
        let session = WKExtendedRuntimeSession()
        session.delegate = self
        session.start()
        runtime = session
        startDate = .now
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        tick()
    }

    /// Ends the session. Only a full minute counts as complete.
    func stop() {
        timer?.invalidate()
        timer = nil
        runtime?.invalidate()
        runtime = nil
    }

    private func tick() {
        guard let startDate, !isComplete else { return }
        elapsed = min(Self.duration, Date.now.timeIntervalSince(startDate))
        if elapsed >= Self.duration {
            isComplete = true
            WKInterfaceDevice.current().play(.success)
            stop()
            return
        }
        let inhale = isInhale
        if inhale != lastInhale {
            lastInhale = inhale
            WKInterfaceDevice.current().play(inhale ? .directionUp : .directionDown)
            if WKAccessibilityIsVoiceOverRunning() {
                AccessibilityNotification.Announcement(inhale ? "Breathe in" : "Breathe out").post()
            }
        }
    }

    // MARK: WKExtendedRuntimeSessionDelegate

    nonisolated func extendedRuntimeSessionDidStart(_ extendedRuntimeSession: WKExtendedRuntimeSession) {}
    nonisolated func extendedRuntimeSessionWillExpire(_ extendedRuntimeSession: WKExtendedRuntimeSession) {}
    nonisolated func extendedRuntimeSession(
        _ extendedRuntimeSession: WKExtendedRuntimeSession,
        didInvalidateWith reason: WKExtendedRuntimeSessionInvalidationReason,
        error: Error?
    ) {}
}
