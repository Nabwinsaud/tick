import ServiceManagement
import SwiftUI

// The sky at a given hour: an icon and two colours.
struct Sky {
    let icon: String
    let colors: [Color]
    var iconColor: Color { icon == "sun.max.fill" ? Color(red: 1, green: 0.82, blue: 0.36) : colors[0] }

    init(hour: Int) {
        switch hour {
        case 5..<8: (icon, colors) = ("sunrise.fill", [Color(red: 1, green: 0.76, blue: 0.44), Color(red: 1, green: 0.48, blue: 0.56)])
        case 8..<17: (icon, colors) = ("sun.max.fill", [Color(red: 0.55, green: 0.9, blue: 1), Color(red: 0.3, green: 0.62, blue: 1)])
        case 17..<20: (icon, colors) = ("sunset.fill", [Color(red: 1, green: 0.58, blue: 0.36), Color(red: 0.76, green: 0.42, blue: 0.96)])
        default: (icon, colors) = ("moon.stars.fill", [Color(red: 0.74, green: 0.78, blue: 1), Color(red: 0.5, green: 0.44, blue: 1)])
        }
    }
}

// A capsule outline that starts at the top centre and runs clockwise, like a clock hand.
struct HourTrack: Shape {
    func path(in rect: CGRect) -> Path {
        let r = rect.height / 2
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addArc(center: CGPoint(x: rect.maxX - r, y: rect.midY), radius: r, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
        p.addArc(center: CGPoint(x: rect.minX + r, y: rect.midY), radius: r, startAngle: .degrees(90), endAngle: .degrees(270), clockwise: false)
        p.closeSubpath()
        return p
    }
}

struct ClockFace: View {
    static func size(scale: Double, seconds: Bool) -> CGSize {
        CGSize(width: (seconds ? 170 : 136) * scale, height: 42 * scale)
    }
    static let uses12Hours = DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: .current)?.contains("a") ?? false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let date: Date
    var scale = 1.0
    var seconds = false

    var body: some View {
        let size = Self.size(scale: scale, seconds: seconds)
        let hour = Calendar.current.component(.hour, from: date)
        let minute = Calendar.current.component(.minute, from: date)
        let sky = Sky(hour: hour)
        let gradient = LinearGradient(colors: sky.colors, startPoint: .topLeading, endPoint: .bottomTrailing)

        let time = (Self.uses12Hours ? String(format: "%d:%02d", (hour + 11) % 12 + 1, minute) : String(format: "%02d:%02d", hour, minute))
            + (seconds ? String(format: ":%02d", Calendar.current.component(.second, from: date)) : "")

        HStack(spacing: 8 * scale) {
            Image(systemName: sky.icon)
                .font(.system(size: 13 * scale, weight: .semibold))
                .foregroundStyle(sky.iconColor)
            HStack(alignment: .firstTextBaseline, spacing: 3 * scale) {
                Text(time)
                    .font(.system(size: 20 * scale, weight: .semibold, design: .rounded).monospacedDigit())
                    .foregroundStyle(.white.opacity(0.92))
                if Self.uses12Hours {
                    Text(hour < 12 ? "am" : "pm")
                        .font(.system(size: 11 * scale, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.45))
                }
            }
        }
        .frame(width: size.width, height: size.height)
        .background {
            Capsule().fill(Color(red: 0.07, green: 0.07, blue: 0.11))
            Capsule().fill(gradient.opacity(0.14))
        }
        .overlay {
            HourTrack().stroke(.white.opacity(0.1), lineWidth: 2).padding(2)
            HourTrack().trim(from: 0, to: Double(minute) / 60)
                .stroke(gradient, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .shadow(color: sky.colors[1].opacity(0.8), radius: 3)
                .padding(2)
                .animation(reduceMotion ? nil : .easeOut(duration: 1.6), value: minute)
            // Each new minute sends a light once around the edge.
            Color.clear.keyframeAnimator(initialValue: 0.0, trigger: reduceMotion ? 0 : minute) { view, lap in
                view.overlay {
                    HourTrack().trim(from: min(max(lap - 0.25, 0), 1), to: min(lap, 1))
                        .stroke(.white.opacity(0.9), style: StrokeStyle(lineWidth: 2, lineCap: .round))
                        .shadow(color: sky.colors[0], radius: 4)
                        .padding(2)
                        .opacity(lap > 0 && lap < 1.25 ? 1 : 0)
                }
            } keyframes: { _ in
                MoveKeyframe(0)
                CubicKeyframe(1.25, duration: 1.6)
            }
        }
        .clipShape(Capsule())
    }
}

// The clock plus its right-click options.
struct ClockView: View {
    @AppStorage("seconds") private var seconds = false
    @AppStorage("scale") private var scale = 1.0
    @State private var startsAtLogin = SMAppService.mainApp.status == .enabled
    let resize: (CGSize) -> Void

    var body: some View {
        Group {
            if seconds {
                TimelineView(.periodic(from: Date(timeIntervalSinceReferenceDate: Date.timeIntervalSinceReferenceDate.rounded(.down)), by: 1)) {
                    ClockFace(date: $0.date, scale: scale, seconds: true)
                }
            } else {
                TimelineView(.everyMinute) { ClockFace(date: $0.date, scale: scale) }
            }
        }
        .contextMenu {
            Picker("Size", selection: $scale) {
                Text("Small").tag(0.8)
                Text("Medium").tag(1.0)
                Text("Large").tag(1.4)
            }
            Toggle("Show Seconds", isOn: $seconds)
            Toggle("Start at Login", isOn: Binding(get: { startsAtLogin }, set: setStartsAtLogin))
            Divider()
            Text("Show or Hide: ⌃⌥T")
            Button("Quit Tick") { NSApp.terminate(nil) }
        }
        .onChange(of: ClockFace.size(scale: scale, seconds: seconds), initial: true) { _, size in resize(size) }
    }

    private func setStartsAtLogin(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            NSAlert(error: error).runModal()
        }
        startsAtLogin = SMAppService.mainApp.status == .enabled
    }
}
