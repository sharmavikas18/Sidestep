import AppKit
import SwiftUI

struct Panel: View {
    @ObservedObject var controller: Controller

    private let accent = Color(red: 0.20, green: 0.48, blue: 0.98)

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            header
            if controller.showSettings {
                settings
            } else {
                pad
                actions
            }
            Divider()
            footer
        }
        .padding(18)
        .frame(width: 340)
        .tint(accent)
    }

    private var header: some View {
        HStack(spacing: 11) {
            Image(nsImage: SidestepIcon.active.image)
                .renderingMode(.template)
                .foregroundStyle(.white)
                .frame(width: 38, height: 38)
                .background(accent.gradient, in: RoundedRectangle(cornerRadius: 12))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text("Sidestep").font(.system(size: 18, weight: .semibold))
                Text(controller.status).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Toggle("Enable gestures", isOn: $controller.enabled)
                .toggleStyle(.switch).labelsHidden().controlSize(.small)
                .help("Enable or pause trackpad gestures")
        }
    }

    private var pad: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18)
                .fill(accent.opacity(0.06))
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(accent.opacity(0.25), lineWidth: 1)
            VStack(spacing: 0) {
                edgePill("light.max", color: .orange)
                Spacer(minLength: 0)
                Text(controller.lastAction ?? "Slide along an edge")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
                edgePill(controller.bottom == .youtube ? "play.rectangle" : "forward.end",
                         color: .purple)
                    .opacity(controller.bottom == .off ? 0.25 : 1)
            }
            .padding(.vertical, 8)
            HStack {
                edgePill("sun.max", color: .orange, tall: true)
                Spacer()
                edgePill("speaker.wave.2", color: accent, tall: true)
            }
            .padding(.horizontal, 8)
        }
        .frame(height: 112)
        .accessibilityHidden(true)
    }

    private func edgePill(_ symbol: String, color: Color, tall: Bool = false) -> some View {
        Image(systemName: symbol).font(.system(size: 11, weight: .semibold))
            .foregroundStyle(color)
            .frame(width: tall ? 23 : 57, height: tall ? 36 : 19)
            .background(color.opacity(0.12), in: Capsule())
    }

    private var actions: some View {
        VStack(spacing: 9) {
            row("speaker.wave.2", "Volume", "Right edge", accent)
            row("sun.max", "Screen brightness", "Left edge", .orange)
            row("light.max", "Keyboard light", "Top edge", .orange)
            row(controller.bottom == .youtube ? "play.rectangle" : "forward.end",
                controller.bottom == .off ? "Disabled" : controller.bottom.rawValue,
                "Bottom edge", .purple)
            if controller.muteCorner {
                row("speaker.slash", "Mute", "Double-tap top right", .secondary)
            }
        }
    }

    private func row(_ symbol: String, _ title: String, _ detail: String, _ color: Color) -> some View {
        HStack(spacing: 9) {
            Image(systemName: symbol)
                .foregroundStyle(color)
                .frame(width: 21)
                .accessibilityHidden(true)
            Text(title)
            Spacer()
            Text(detail).foregroundStyle(.secondary)
        }
        .font(.system(size: 12))
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 10) {
            Picker("Bottom edge", selection: $controller.bottom) {
                ForEach(BottomMode.allCases) { Text($0.rawValue).tag($0) }
            }
            Slider(value: $controller.width, in: 0.045...0.17) { Text("Edge width") }
            Toggle("Hold Option to activate", isOn: $controller.optionRequired)
            Toggle("Keep pointer still during slides", isOn: $controller.holdPointer)
            Toggle("Haptic feedback", isOn: $controller.haptics)
            Toggle("Double-tap top right to mute", isOn: $controller.muteCorner)
            Toggle("Open at login", isOn: Binding(
                get: { controller.startsAtLogin }, set: { controller.setLogin($0) }
            ))
            if let note = controller.loginNote {
                Text(note).font(.caption).foregroundStyle(.secondary)
            }
            Button("Rescan trackpad") { controller.rescan() }
                .buttonStyle(.link)
        }
        .font(.system(size: 12))
        .onAppear { controller.refreshLogin() }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 11) {
            if !controller.canPostEvents {
                Button("Allow Media Keys") { controller.requestAccess() }
                    .buttonStyle(.borderedProminent)
                    .help("Allow Sidestep to send media keys and control the pointer")
            }
            if controller.needsInputMonitoring {
                Button("Open Input Monitoring Settings") { controller.requestInputMonitoring() }
                    .buttonStyle(.borderedProminent)
                    .help("Allow Sidestep to read trackpad touches")
            }
            if controller.showYouTubeSetup {
                Text("Open brave://extensions in Brave or chrome://extensions in Chrome. Turn on Developer mode, choose Load unpacked, then select the Sidestep for Chrome folder. Reload YouTube.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack {
                Button(controller.showSettings ? "Done" : "Settings") { controller.showSettings.toggle() }
                Button(controller.showYouTubeSetup ? "Hide setup" : "YouTube setup") { controller.showYouTubeSetup.toggle() }
                Spacer()
                Button("Quit") { NSApp.terminate(nil) }
                    .keyboardShortcut("q", modifiers: .command)
            }
            .controlSize(.small)
        }
    }
}
