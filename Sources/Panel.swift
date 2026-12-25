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
                edgePill(.top)
                Spacer(minLength: 0)
                Text(controller.lastAction ?? "Slide along an edge")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
                edgePill(.bottom)
            }
            .padding(.vertical, 8)
            HStack {
                edgePill(.left)
                Spacer()
                edgePill(.right)
            }
            .padding(.horizontal, 8)
        }
        .frame(height: 112)
    }

    private func appearance(_ action: EdgeAction) -> (symbol: String, color: Color) {
        switch action {
        case .volume: return ("speaker.wave.2", accent)
        case .display: return ("sun.max", .orange)
        case .keyboard: return ("light.max", .orange)
        case .youtube: return ("play.rectangle", .purple)
        case .tracks: return ("forward.end", .purple)
        case .off: return ("minus", .secondary)
        }
    }

    private func edgePill(_ edge: Edge) -> some View {
        let action = controller.mappings[edge]
        let style = appearance(action)
        return Menu {
            ForEach(EdgeAction.allCases) { choice in
                Button {
                    controller.mappings[edge] = choice
                } label: {
                    Label(choice.rawValue, systemImage: choice == action ? "checkmark" : appearance(choice).symbol)
                }
            }
        } label: {
            Image(systemName: style.symbol).font(.system(size: 11, weight: .semibold))
                .foregroundStyle(style.color)
                .frame(width: edge.horizontal ? 57 : 23, height: edge.horizontal ? 20 : 36)
                .background(style.color.opacity(0.12), in: Capsule())
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .accessibilityLabel("\(edge.rawValue.capitalized) edge, \(action.rawValue)")
        .help("Change \(edge.rawValue) edge · \(action.rawValue)")
    }

    private var actions: some View {
        VStack(spacing: 8) {
            ForEach(Edge.allCases, id: \.self) { edge in
                let style = appearance(controller.mappings[edge])
                HStack {
                    Image(systemName: style.symbol)
                        .foregroundStyle(style.color)
                        .frame(width: 21)
                        .accessibilityHidden(true)
                    Text("\(edge.rawValue.capitalized) edge")
                    Spacer()
                    Picker("\(edge.rawValue.capitalized) edge", selection: $controller.mappings[edge]) {
                        ForEach(EdgeAction.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .labelsHidden()
                    .frame(width: 177)
                }
            }
            HStack {
                if controller.muteCorner {
                    Label("Double-tap top right to mute", systemImage: "speaker.slash")
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("Reset edges") { controller.mappings = EdgeMappings() }
                    .buttonStyle(.link)
            }
        }
        .controlSize(.small)
        .font(.system(size: 12))
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 10) {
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
