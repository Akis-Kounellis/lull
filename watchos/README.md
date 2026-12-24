# Lull for Apple Watch

A watch-only SwiftUI app for watchOS 26 and later, designed for Apple Watch Series 12 on watchOS 27.

## Open it in Xcode

1. Install XcodeGen: `brew install xcodegen`
2. In this folder run `xcodegen generate`, then open `Lull.xcodeproj`.
3. Set your team in Signing & Capabilities (or fill `DEVELOPMENT_TEAM` in `project.yml`).
4. Run on a paired Apple Watch to see real data. In the Simulator, which has no sleep data, the app shows the sample night from the design.

This code was written outside Xcode and hasn't been compiled yet. Expect a short round of build fixes on the first open.

## Build without a Mac

Every push that changes `watchos/` runs `.github/workflows/watchos.yml` on a GitHub-hosted Mac. It generates the project, builds the app, runs it in the Apple Watch Simulator and saves a screenshot of each screen. The build log and screenshots go to the `ci-results` branch. You can also start it by hand from the Actions tab (Run workflow).

The simulator screenshots use the app's demo launch options (`App/DemoLaunch.swift`), so each screen opens directly with the sample night.

## What it does

| Page | Source | Notes |
|---|---|---|
| Last Night | `Views/LastNightView.swift` | Lull's own score (`Model/SleepScore.swift`). Apps can't read Apple's Sleep Score, so the number can differ from Apple's Sleep app. |
| Stages | `Views/StagesView.swift` | Awake, REM, Core and Deep from HealthKit `sleepAnalysis`. |
| Vitals | `Views/VitalsView.swift`, `Views/VitalDetailView.swift` | Heart rate, respiratory rate, blood oxygen, wrist temperature (change from your baseline) and HRV (SDNN). The usual range needs 7 nights. |
| Bedtime | `Views/BedtimeView.swift` | The app's own bedtime and the Guided Breathing action. |
| Routine | `Views/RoutineView.swift` | System time pickers. Apple's Sleep schedule and Sleep Focus can't be read or set by apps, so Lull keeps its own times. |
| Breathing | `Breathing/` | 1 minute, 6 breaths (4 s in, 6 s out), mindfulness runtime session, haptic at each phase. |

Lull only reads Health data. It writes nothing and sends nothing off the watch.

## Design system choices

- Vertical page view for the five main pages, so the Digital Crown moves between them and the system draws the page indicator.
- System controls throughout: `DatePicker`, `Picker`, toolbar buttons and the `.glassProminent` button style for the one primary action per screen.
- System colours (`.indigo` accent, `.orange`, `.cyan`, `.blue`, `.indigo` for the stages), so Increase Contrast adapts them.
- Text styles only, so Dynamic Type scales everything. At accessibility sizes, Stages switches to one column, Vitals rows stack, and chart day labels become single letters.

## Accessibility

- VoiceOver: each vital row is read as one element ("Heart Rate, 54 beats per minute, Typical"). Charts and the hypnogram have spoken summaries.
- Breathing: a haptic at every breath in and out, plus spoken announcements when VoiceOver is on. With Reduce Motion the orb fades instead of scaling.
- Double tap (`handGestureShortcut(.primaryAction)`) on Guided Breathing, Continue and Done.
- Siri, Shortcuts and the Action button: "Start guided breathing in Lull" (`Intents/StartBreathingIntent.swift`).
