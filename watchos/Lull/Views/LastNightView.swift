import SwiftUI

/// Page 1: Lull's own sleep score for last night.
struct LastNightView: View {
    @Environment(HealthStore.self) private var health
    @Environment(RoutineSettings.self) private var routine

    var body: some View {
        ScrollView {
            if let night = health.lastNight {
                let score = score(night)
                let label = SleepScore.label(for: score)
                VStack(spacing: 8) {
                    ScoreRing(score: score, label: label)
                    HStack(alignment: .top) {
                        Stat(value: durationText(minutes: night.asleepMinutes), caption: "Asleep")
                        Stat(value: "\(Int(night.awakeMinutes.rounded())) min", caption: "Awake")
                    }
                    if let average = average {
                        Text("14-night average: \(average)")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                NoDataView()
            }
        }
        .navigationTitle("Last Night")
    }

    private func score(_ night: SleepNight) -> Int {
        SleepScore.score(for: night, timeInBedMinutes: routine.timeInBedMinutes, bedtimeMinutes: routine.bedtimeMinutes)
    }

    private var average: Int? {
        let nights = health.nights.prefix(14)
        guard nights.count >= 3 else { return nil }
        let total = nights.map(score).reduce(0, +)
        return Int((Double(total) / Double(nights.count)).rounded())
    }
}

private struct ScoreRing: View {
    let score: Int
    let label: String
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 110

    var body: some View {
        ZStack {
            Circle().stroke(Color.gray.opacity(0.35), lineWidth: 9)
            Circle()
                .trim(from: 0, to: CGFloat(score) / 100)
                .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Text("\(score)")
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    .monospacedDigit()
                    .minimumScaleFactor(0.5)
                Text(label)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .minimumScaleFactor(0.7)
            }
            .padding(14)
        }
        .frame(width: min(size, 150), height: min(size, 150))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Lull sleep score, \(score) out of 100, \(label)")
    }
}

private struct Stat: View {
    let value: String
    let caption: String
    var body: some View {
        VStack(spacing: 0) {
            Text(value).font(.headline).monospacedDigit()
            Text(caption).font(.footnote).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack { LastNightView() }
        .environment(HealthStore.preview)
        .environment(RoutineSettings())
}
