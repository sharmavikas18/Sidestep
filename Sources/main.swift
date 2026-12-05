import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let controller = Controller()
    private let popover = NSPopover()
    private var statusItem: NSStatusItem?
    private var controlsWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        controller.start()
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = item.button {
            let image = NSImage(systemSymbolName: "trackpad", accessibilityDescription: "Sidestep")
            image?.isTemplate = true
            button.image = image
            button.target = self
            button.action = #selector(togglePanel(_:))
            button.toolTip = "Sidestep"
        }
        statusItem = item
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: Panel(controller: controller))

        showControls()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        showControls()
        return false
    }

    private func showControls() {
        popover.performClose(nil)
        if controlsWindow == nil {
            let window = NSWindow(
                contentRect: .zero, styleMask: [.titled, .closable],
                backing: .buffered, defer: false
            )
            window.title = "Sidestep"
            window.isReleasedWhenClosed = false
            window.contentViewController = NSHostingController(rootView: Panel(controller: controller))
            window.center()
            controlsWindow = window
        }
        controlsWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationWillTerminate(_ notification: Notification) {
        controller.stop()
    }

    @objc private func togglePanel(_ button: NSStatusBarButton) {
        if popover.isShown {
            popover.performClose(button)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
    }
}

if CommandLine.arguments.contains("--self-check") {
    let trackpad = Trackpad()
    print("Trackpad stream: \(trackpad.start().rawValue)")
    print("Keyboard backlight level: \(KeyboardLight().level().map { String($0) } ?? "unavailable")")
    print("Input Monitoring: \(CGPreflightListenEventAccess() ? "granted" : "not granted")")
    print("Media key posting: \(CGPreflightPostEventAccess() ? "granted" : "not granted")")
    trackpad.stop()
} else {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)
    app.run()
}
