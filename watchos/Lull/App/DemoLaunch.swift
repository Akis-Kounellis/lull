import Foundation

/// Launch options for demos and simulator screenshots, for example:
/// `xcrun simctl launch <device> com.akiskounellis.lull.watchkitapp -demo -page 2 -vital heartRate`
/// `-demo` skips the first-launch screen; `-page` opens a main page (0 to 4);
/// `-vital` opens a vital's detail; `-breathing` opens the breathing exercise.
enum DemoLaunch {
    private static let arguments = ProcessInfo.processInfo.arguments

    static var isDemo: Bool { arguments.contains("-demo") }
    static var showBreathing: Bool { arguments.contains("-breathing") }
    static var page: Int { Int(value(for: "-page") ?? "") ?? 0 }
    /// `-edit Bedtime` or `-edit "Wake Up"` opens that time picker on the Routine page.
    static var editField: String? { value(for: "-edit") }
    static var vital: VitalKind? { value(for: "-vital").flatMap(VitalKind.init(rawValue:)) }

    private static func value(for key: String) -> String? {
        guard let index = arguments.firstIndex(of: key), arguments.indices.contains(index + 1) else { return nil }
        return arguments[index + 1]
    }
}
