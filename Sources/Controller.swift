import AppKit
import ServiceManagement
import SwiftUI

final class Controller: ObservableObject {
    private let defaults = UserDefaults.standard
    private let trackpad = Trackpad()
    private let cursor = CursorHold()
    private lazy var keyboard = KeyboardLight()
    private var gesture = GestureEngine()
    private var timer: Timer?
    private var lastFrame = 0.0
    private var trackpadStatus = TrackpadStatus.unavailable
    private var inputAccess = false
    private var lastPermissionCheck = 0.0
    private var sleeping = false

    @Published private(set) var canPostEvents = false
    @Published private(set) var needsInputMonitoring = false
    @Published private(set) var status = "Starting…"
    @Published private(set) var lastAction: String?
    @Published private(set) var loginNote: String?
    @Published private(set) var startsAtLogin = false

    @Published var showSettings = false
    @Published var showYouTubeSetup = false

    @Published var enabled = true {
        didSet { defaults.set(enabled, forKey: "enabled"); refresh() }
    }
    @Published var width = 0.09 {
        didSet { defaults.set(width, forKey: "width"); resetGesture() }
    }
    @Published var mappings = EdgeMappings() {
        didSet {
            guard mappings != oldValue else { return }
            gesture.mappingsChanged()
            cursor.active = false
            mappings.save(to: defaults)
            lastAction = nil
        }
    }
    @Published var optionRequired = false {
        didSet { defaults.set(optionRequired, forKey: "optionRequired"); resetGesture() }
    }
    @Published var haptics = true {
        didSet { defaults.set(haptics, forKey: "haptics") }
    }
    @Published var holdPointer = true {
        didSet { defaults.set(holdPointer, forKey: "holdPointer"); refresh() }
    }
    @Published var muteCorner = true {
        didSet { defaults.set(muteCorner, forKey: "muteCorner"); resetGesture() }
    }

    init() {
        defaults.register(defaults: ["enabled": true, "width": 0.09,
                                     "haptics": true, "muteCorner": true, "holdPointer": true])
        enabled = defaults.bool(forKey: "enabled")
        width = min(0.17, max(0.045, defaults.double(forKey: "width")))
        mappings = EdgeMappings(defaults: defaults)
        optionRequired = defaults.bool(forKey: "optionRequired")
        haptics = defaults.bool(forKey: "haptics")
        holdPointer = defaults.bool(forKey: "holdPointer")
        muteCorner = defaults.bool(forKey: "muteCorner")
    }

    func start() {
        trackpad.onFrame = { [weak self] frame in self?.receive(frame) }
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(sleep), name: NSWorkspace.willSleepNotification, object: nil
        )
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(wake), name: NSWorkspace.didWakeNotification, object: nil
        )
        let timer = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
        refresh()
    }

    func stop() {
        timer?.invalidate()
        trackpad.stop()
        cursor.remove()
        NSWorkspace.shared.notificationCenter.removeObserver(self)
    }

    func requestAccess() {
        _ = CGRequestPostEventAccess()
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    func requestInputMonitoring() {
        _ = CGRequestListenEventAccess()
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent") {
            NSWorkspace.shared.open(url)
        }
    }

    func rescan() {
        trackpad.stop()
        trackpadStatus = .unavailable
        resetGesture()
        refresh()
    }

    func refreshLogin() {
        startsAtLogin = SMAppService.mainApp.status == .enabled
    }

    func setLogin(_ enabled: Bool) {
        do {
            if enabled { try SMAppService.mainApp.register() }
            else { try SMAppService.mainApp.unregister() }
            loginNote = SMAppService.mainApp.status == .requiresApproval
                ? "Finish enabling Sidestep in System Settings → Login Items." : nil
        } catch {
            loginNote = "Move Sidestep to Applications to enable Open at Login."
        }
        refreshLogin()
    }

    @objc private func sleep() {
        sleeping = true
        refresh()
    }

    @objc private func wake() {
        sleeping = false
        refresh()
    }

    private func tick() {
        let now = ProcessInfo.processInfo.systemUptime
        if now - lastPermissionCheck >= 1 {
            lastPermissionCheck = now
            if canPostEvents != CGPreflightPostEventAccess() ||
                (trackpadStatus == .permissionRequired && inputAccess != CGPreflightListenEventAccess()) {
                refresh()
            }
        }
        if lastFrame > 0 && now - lastFrame > 0.25 {
            lastFrame = 0
            gesture.expireInactiveGesture()
            cursor.active = false
        }
    }

    private func refresh() {
        canPostEvents = CGPreflightPostEventAccess()
        if enabled && !sleeping {
            trackpadStatus = trackpad.start()
        } else {
            trackpad.stop()
            trackpadStatus = .unavailable
            resetGesture()
        }

        inputAccess = CGPreflightListenEventAccess()
        needsInputMonitoring = trackpadStatus == .permissionRequired && !inputAccess
        if !enabled { status = "Paused" }
        else if sleeping { status = "Sleeping" }
        else if needsInputMonitoring { status = "Input Monitoring access required" }
        else if trackpadStatus == .permissionRequired { status = "Trackpad access blocked. Reopen Sidestep." }
        else if trackpadStatus != .ready { status = "No supported trackpad detected" }
        else if !canPostEvents { status = "Media key access required" }
        else { status = "Gestures active" }

        if holdPointer && canPostEvents && trackpadStatus == .ready { _ = cursor.install() }
        else { cursor.remove() }
    }

    private func resetGesture() {
        gesture.reset()
        cursor.active = false
    }

    private func receive(_ frame: TouchFrame) {
        guard enabled else { return }
        lastFrame = ProcessInfo.processInfo.systemUptime
        let canStart = !optionRequired || CGEventSource.flagsState(.combinedSessionState).contains(.maskAlternate)
        let youtubeAvailable = mappings.usesYouTube && YouTubeControl.supports(NSWorkspace.shared.frontmostApplication)
        let action = gesture.receive(frame, width: width, mappings: mappings,
                                     youtubeAvailable: youtubeAvailable,
                                     canStart: canStart, muteEnabled: muteCorner)
        cursor.active = canPostEvents && gesture.isSliding
        guard let action else { return }
        guard canPostEvents else {
            lastAction = "Gesture detected · media keys blocked"
            return
        }

        switch action {
        case .mute:
            MediaKey.mute.post()
            lastAction = "Mute toggled"
        case .step(let control, let steps):
            let increase = steps > 0
            switch control {
            case .volume:
                post(increase ? .volumeUp : .volumeDown, count: abs(steps))
                lastAction = increase ? "Volume up" : "Volume down"
            case .display:
                post(increase ? .displayUp : .displayDown, count: abs(steps))
                lastAction = increase ? "Screen brighter" : "Screen dimmer"
            case .keyboard:
                if !keyboard.adjust(steps) {
                    post(increase ? .keyLightUp : .keyLightDown, count: abs(steps))
                }
                lastAction = increase ? "Keyboard brighter" : "Keyboard dimmer"
            case .youtube:
                YouTubeControl.post(steps)
                lastAction = increase ? "Seek forward" : "Seek backward"
            case .tracks:
                post(increase ? .nextTrack : .previousTrack, count: 1)
                lastAction = increase ? "Next track" : "Previous track"
            case .off:
                return
            }
        }
        if haptics { NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now) }
    }

    private func post(_ key: MediaKey, count: Int) {
        for _ in 0..<count { key.post() }
    }
}
