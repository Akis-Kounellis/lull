import SwiftUI
import Charts

/// Detail for one vital: last night's value and the last 7 nights against the usual range.
/// No navigation title here: watchOS shows only the back button on pushed views.
struct VitalDetailView: View {
    let reading: VitalReading
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                Text(reading.kind.title)
                    .font(.headline)
                    .foregroundStyle(.tint)
                    .accessibilityAddTraits(.isHeader)

                (Text(reading.formatted)
                    .font(.system(.title, design: .rounded).weight(.bold))
                    + Text(" \(reading.kind.unit)").font(.headline))
                    .monospacedDigit()
                    .accessibilityLabel("\(reading.formatted) \(reading.kind.spokenUnit)")

                HStack(spacing: 4) {
                    Text(reading.kind == .wristTemperature ? "From your usual" : "Last night")
                    Text("·").accessibilityHidden(true)
                    Text(reading.status.rawValue)
                        .foregroundStyle(reading.status == .typical ? Color.secondary : Color.accentColor)
                        .fontWeight(reading.status == .typical ? .regular : .semibold)
                }
                .font(.footnote)
                .foregroundStyle(.secondary)

                chart
                    .frame(height: 70)
                    .padding(.top, 4)

                if let absolute = reading.absolute {
                    Text("\(absolute.formatted(.number.precision(.fractionLength(1)))) °C")
                        .font(.headline)
                        + Text(" at the wrist").foregroundStyle(.secondary)
                } else if let usual = reading.usual {
                    Text("Usual ").foregroundStyle(.secondary)
                        + Text("\(format(usual.lowerBound))–\(format(usual.upperBound)) \(reading.kind.unit)").font(.headline)
                }
                Text(reading.kind.note)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func format(_ v: Double) -> String {
        reading.kind == .respiratoryRate
            ? v.formatted(.number.precision(.fractionLength(1)))
            : v.formatted(.number.precision(.fractionLength(0)))
    }

    private func dayLabel(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(typeSize.isAccessibilitySize ? .narrow : .short))
    }

    private var yDomain: ClosedRange<Double> {
        var values = reading.week.map(\.value)
        if let usual = reading.usual { values += [usual.lowerBound, usual.upperBound] }
        if reading.kind == .wristTemperature { values.append(0) }
        let lo = values.min() ?? 0, hi = values.max() ?? 1
        let pad = max((hi - lo) * 0.15, 0.1)
        return (lo - pad)...(hi + pad)
    }

    @ViewBuilder private var chart: some View {
        let last = reading.week.last?.date
        Chart(reading.week) { point in
            if reading.kind == .wristTemperature {
                BarMark(
                    x: .value("Night", dayLabel(point.date)),
                    yStart: .value("Change", 0),
                    yEnd: .value("Change", point.value)
                )
                .foregroundStyle(point.date == last ? Color.accentColor : Color.gray)
            } else {
                LineMark(x: .value("Night", dayLabel(point.date)), y: .value(reading.kind.title, point.value))
                    .foregroundStyle(Color.gray)
                PointMark(x: .value("Night", dayLabel(point.date)), y: .value(reading.kind.title, point.value))
                    .foregroundStyle(point.date == last ? Color.accentColor : Color.gray)
                    .symbolSize(point.date == last ? 60 : 30)
            }
        }
        .chartYScale(domain: yDomain)
        .chartYAxis(.hidden)
        .chartBackground { proxy in
            GeometryReader { geo in
                if let usual = reading.usual, let plot = proxy.plotFrame,
                   let top = proxy.position(forY: usual.upperBound),
                   let bottom = proxy.position(forY: usual.lowerBound) {
                    let frame = geo[plot]
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.18))
                        .frame(width: frame.width, height: max(0, bottom - top))
                        .position(x: frame.midX, y: frame.minY + (top + bottom) / 2)
                }
            }
        }
        .accessibilityLabel("\(reading.kind.title), last 7 nights")
    }
}

#Preview {
    NavigationStack {
        VitalDetailView(reading: SampleData.vitals[.heartRate]!)
    }
}
