import AppKit
import Carbon
import Combine
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let controller = Controller()
    private var statusItem: NSStatusItem?
    private var controlsWindow: NSWindow?
    private var statusObservation: AnyCancellable?

    func applicationDidFinishLaunching(_ notification: Notification) {
        controller.start()
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem = item
        if let button = item.button {
            button.target = self
            button.action = #selector(handleStatusClick(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            button.setAccessibilityHelp("Click to turn gestures on or off. Right-click for controls.")
        }
        statusObservation = controller.$status.removeDuplicates().sink { [weak self] status in
            self?.updateStatusItem(status: status)
        }

        showControls()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        showControls()
        return false
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    private func showControls() {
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

    @objc private func handleStatusClick(_ button: NSStatusBarButton) {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true {
            showControls()
        } else {
            controller.enabled.toggle()
        }
    }

    private func updateStatusItem(status: String) {
        guard let button = statusItem?.button else { return }
        let icon: SidestepIcon =
            status == "Paused" ? .paused : status == "Gestures active" ? .active : .waiting
        button.image = icon.image
        button.toolTip = "Sidestep · \(status). Click to toggle; right-click for controls."
        button.setAccessibilityLabel("Sidestep, \(status)")
    }
}

private func reopenControls(_ pid: pid_t) -> Bool {
    let event = NSAppleEventDescriptor(eventClass: AEEventClass(kCoreEventClass),
                                       eventID: AEEventID(kAEReopenApplication),
                                       targetDescriptor: NSAppleEventDescriptor(processIdentifier: pid),
                                       returnID: AEReturnID(kAutoGenerateReturnID),
                                       transactionID: AETransactionID(kAnyTransactionID))
    do {
        let reply = try event.sendEvent(options: [.waitForReply, .neverInteract], timeout: 1)
        return (reply.paramDescriptor(forKeyword: AEKeyword(keyErrorNumber))?.int32Value ?? 0) == 0
    } catch {
        return false
    }
}

private func runApp() throws {
    let app = NSApplication.shared
    let identifier = Bundle.main.bundleIdentifier ?? "com.sidestep.trackpad"
    let url = try InstanceLock.location(for: identifier)
    let lock = try acquireForLaunch(at: url, peers: {
        NSRunningApplication.runningApplications(withBundleIdentifier: identifier).compactMap {
            guard $0.processIdentifier != getpid(), !$0.isTerminated else { return nil }
            return LaunchPeer(pid: $0.processIdentifier, ready: $0.isFinishedLaunching)
        }
    }, reopen: reopenControls, fallback: { pid in
        // Opening the running bundle through Launch Services requests a reopen
        // even on legacy builds whose controls window has been closed.
        guard let target = NSRunningApplication(processIdentifier: pid),
              target.bundleIdentifier == identifier, let bundle = target.bundleURL else { return }
        NSWorkspace.shared.open(bundle)
    }, refresh: {
        // AppKit updates running application properties on the main run loop.
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
    })
    guard let lock else { return }
    withExtendedLifetime(lock) {
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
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
    do {
        try runApp()
    } catch {
        NSAlert(error: error).runModal()
        exit(EXIT_FAILURE)
    }
}
