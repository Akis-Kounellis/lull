import SwiftUI

/// Page 2: last night's sleep stages over time.
struct StagesView: View {
    @Environment(HealthStore.self) private var health
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ScrollView {
            if let night = health.lastNight {
                VStack(alignment: .leading, spacing: 10) {
                    Hypnogram(night: night)
                        .frame(height: 70)
                    HStack {
                        Text(night.start, format: .dateTime.hour().minute())
                        Spacer()
                        Text(night.end, format: .dateTime.hour().minute())
                    }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
                    .accessibilityHidden(true)

                    // Two columns normally, one column at accessibility text sizes.
                    let columns = typeSize.isAccessibilitySize ? 1 : 2
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), alignment: .leading), count: columns), spacing: 8) {
                        ForEach(SleepStage.allCases) { stage in
                            StageTotal(stage: stage, minutes: night.minutes(stage), inline: typeSize.isAccessibilitySize)
                        }
                    }
                }
            } else {
                NoDataView()
            }
        }
        .navigationTitle("Stages")
    }
}

/// Four lanes, Awake at the top and Deep at the bottom, as in Apple's Sleep app.
private struct Hypnogram: View {
    let night: SleepNight

    var body: some View {
        GeometryReader { geo in
            let total = max(1, night.end.timeIntervalSince(night.start))
            let laneHeight = (geo.size.height - 12) / 4
            ZStack(alignment: .topLeading) {
                ForEach(Array(SleepStage.allCases.enumerated()), id: \.offset) { index, _ in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.gray.opacity(0.18))
                        .frame(height: laneHeight)
                        .offset(y: CGFloat(index) * (laneHeight + 4))
                }
                ForEach(night.segments) { segment in
                    let lane = SleepStage.allCases.firstIndex(of: segment.stage) ?? 0
                    let x = segment.start.timeIntervalSince(night.start) / total * geo.size.width
                    let w = max(1.5, segment.end.timeIntervalSince(segment.start) / total * geo.size.width)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(segment.stage.color)
                        .frame(width: w, height: laneHeight)
                        .offset(x: x, y: CGFloat(lane) * (laneHeight + 4))
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(summary)
    }

    private var summary: String {
        let from = night.start.formatted(date: .omitted, time: .shortened)
        let to = night.end.formatted(date: .omitted, time: .shortened)
        return "Sleep stages from \(from) to \(to). Awake \(durationText(minutes: night.minutes(.awake))), REM \(durationText(minutes: night.minutes(.rem))), Core \(durationText(minutes: night.minutes(.core))), Deep \(durationText(minutes: night.minutes(.deep)))."
    }
}

private struct StageTotal: View {
    let stage: SleepStage
    let minutes: Double
    let inline: Bool

    var body: some View {
        let label = HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 2).fill(stage.color).frame(width: 7, height: 7)
            Text(stage.title).font(.footnote).foregroundStyle(.secondary)
        }
        let value = Text(durationText(minutes: minutes)).font(.headline).monospacedDigit()
        Group {
            if inline {
                HStack { label; Spacer(); value }
            } else {
                VStack(alignment: .leading, spacing: 0) { label; value }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(stage.title), \(durationText(minutes: minutes))")
    }
}

#Preview {
    NavigationStack { StagesView() }
        .environment(HealthStore.preview)
}
