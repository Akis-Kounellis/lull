import SwiftUI

/// Page 3: last night's vitals compared with the person's usual range.
struct VitalsView: View {
    @Environment(HealthStore.self) private var health

    var body: some View {
        List {
            if health.vitals.isEmpty {
                NoDataView(message: "Vitals need a few nights of sleep with Apple Watch. They appear here once Health has them.")
                    .listRowBackground(Color.clear)
            }
            ForEach(VitalKind.allCases) { kind in
                if let reading = health.vitals[kind] {
                    NavigationLink(value: kind) {
                        VitalRow(reading: reading)
                    }
                }
            }
        }
        .navigationTitle("Vitals")
    }
}

private struct VitalRow: View {
    let reading: VitalReading
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let status = Text(reading.status.rawValue)
            .font(.footnote.weight(reading.status == .typical ? .regular : .semibold))
            .foregroundStyle(reading.status.color)
        let number = Text(reading.formatted).font(.headline).monospacedDigit()
        let unit = Text(reading.kind.unit).font(.footnote).foregroundStyle(.secondary)
        let value = Text("\(number) \(unit)")
        VStack(alignment: .leading, spacing: 2) {
            if typeSize.isAccessibilitySize {
                Text(reading.kind.title).font(.footnote).foregroundStyle(.secondary)
                value
                HStack { status; Spacer(); RangeMark(reading: reading).frame(width: 52, height: 10) }
            } else {
                HStack(alignment: .firstTextBaseline) {
                    Text(reading.kind.title).font(.footnote).foregroundStyle(.secondary)
                    Spacer()
                    status
                }
                HStack {
                    value
                    Spacer()
                    RangeMark(reading: reading).frame(width: 52, height: 10)
                }
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(reading.kind.title), \(reading.formatted) \(reading.kind.spokenUnit), \(reading.status.rawValue)")
        .accessibilityHint("Shows the last 7 nights")
    }
}

/// Small range bar: the shaded band is the usual range, the dot is last night.
/// Wrist temperature shows a 7-night sparkline instead.
struct RangeMark: View {
    let reading: VitalReading

    var body: some View {
        GeometryReader { geo in
            if reading.kind == .wristTemperature {
                sparkline(in: geo.size)
            } else if let usual = reading.usual {
                // The usual range fills the middle 40% of the bar, as in the design.
                let span = max(usual.upperBound - usual.lowerBound, 0.0001)
                let lower = usual.lowerBound - span * 0.75
                let fraction = min(1, max(0, (reading.value - lower) / (span / 0.4)))
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.gray.opacity(0.35))
                    // #8E8E93: 4.3:1 against the card, so the usual range stays visible (WCAG 1.4.11).
                    Capsule().fill(Color(red: 0.557, green: 0.557, blue: 0.576))
                        .frame(width: geo.size.width * 0.4)
                        .offset(x: geo.size.width * 0.3)
                    // Dark ring in the card colour keeps the marker readable on the band.
                    Circle()
                        .fill(Color(red: 0.173, green: 0.173, blue: 0.18))
                        .frame(width: 15, height: 15)
                        .offset(x: geo.size.width * fraction - 7.5)
                    Circle()
                        .fill(reading.status == .typical ? Color.white : Color.accentColor)
                        .frame(width: 9, height: 9)
                        .offset(x: geo.size.width * fraction - 4.5)
                }
                .frame(height: 5)
                .frame(maxHeight: .infinity)
            }
        }
        .accessibilityHidden(true)
    }

    private func sparkline(in size: CGSize) -> some View {
        let values = reading.week.map(\.value)
        let lo = (values.min() ?? -0.5) - 0.1, hi = (values.max() ?? 0.5) + 0.1
        return Path { path in
            for (i, v) in values.enumerated() {
                let x = values.count > 1 ? size.width * CGFloat(i) / CGFloat(values.count - 1) : 0
                let y = size.height * CGFloat(1 - (v - lo) / (hi - lo))
                if i == 0 { path.move(to: CGPoint(x: x, y: y)) } else { path.addLine(to: CGPoint(x: x, y: y)) }
            }
        }
        .stroke(Color.secondary, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
    }
}

#Preview {
    NavigationStack { VitalsView() }
        .environment(HealthStore.preview)
}
