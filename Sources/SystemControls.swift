import AppKit
import Carbon
import Darwin

enum MediaKey: Int {
    case volumeUp = 0, volumeDown = 1, displayUp = 2, displayDown = 3, mute = 7
    case nextTrack = 17, previousTrack = 18, keyLightUp = 21, keyLightDown = 22

    func post() {
        for state in [0xA, 0xB] {
            let data = (rawValue << 16) | (state << 8)
            NSEvent.otherEvent(with: .systemDefined, location: .zero,
                               modifierFlags: NSEvent.ModifierFlags(rawValue: UInt(state << 8)),
                               timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: 0,
                               context: nil, subtype: 8, data1: data, data2: -1)?
                .cgEvent?.post(tap: .cghidEventTap)
        }
    }
}

final class KeyboardLight {
    private let client: NSObject?
    private let keyboard: UInt64?

    init() {
        _ = dlopen("/System/Library/PrivateFrameworks/CoreBrightness.framework/CoreBrightness",
                   RTLD_LAZY | RTLD_LOCAL)
        let clientClass = NSClassFromString("KeyboardBrightnessClient") as? NSObject.Type
        let client = clientClass?.init()
        self.client = client
        let selector = NSSelectorFromString("copyKeyboardBacklightIDs")
        typealias CopyIDs = @convention(c) (AnyObject, Selector) -> Unmanaged<NSArray>?
        if let client, let method = client.method(for: selector), client.responds(to: selector) {
            let ids = unsafeBitCast(method, to: CopyIDs.self)(client, selector)?.takeRetainedValue()
            keyboard = (ids?.firstObject as? NSNumber)?.uint64Value
        } else {
            keyboard = nil
        }
    }

    func level() -> Float? {
        let selector = NSSelectorFromString("brightnessForKeyboard:")
        guard let client, let keyboard, client.responds(to: selector),
              let method = client.method(for: selector) else { return nil }
        typealias Read = @convention(c) (AnyObject, Selector, UInt64) -> Float
        let level = unsafeBitCast(method, to: Read.self)(client, selector, keyboard)
        return (0...1).contains(level) ? level : nil
    }

    func adjust(_ steps: Int) -> Bool {
        let selector = NSSelectorFromString("setBrightness:forKeyboard:")
        guard let client, let keyboard, let level = level(),
              client.responds(to: selector), let method = client.method(for: selector) else { return false }
        typealias Set = @convention(c) (AnyObject, Selector, Float, UInt64) -> ObjCBool
        let next = min(1, max(0, level + Float(steps) / 16))
        return unsafeBitCast(method, to: Set.self)(client, selector, next, keyboard).boolValue
    }
}

enum YouTubeControl {
    private static let browserIDs: Set<String> = ["com.google.Chrome", "com.brave.Browser"]

    static func supports(_ application: NSRunningApplication?) -> Bool {
        guard let id = application?.bundleIdentifier else { return false }
        return browserIDs.contains(id)
    }

    static func post(_ steps: Int) {
        guard let browser = NSWorkspace.shared.frontmostApplication,
              supports(browser) else { return }
        let key = CGKeyCode(steps > 0 ? kVK_F19 : kVK_F18)
        for _ in 0..<abs(steps) {
            for pressed in [true, false] {
                let event = CGEvent(keyboardEventSource: nil, virtualKey: key, keyDown: pressed)
                event?.flags = []
                event?.postToPid(browser.processIdentifier)
            }
        }
    }
}

final class CursorHold {
    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    var active = false

    func install() -> Bool {
        if tap != nil { return true }
        let moved = CGEventMask(1) << CGEventType.mouseMoved.rawValue
        let context = Unmanaged.passUnretained(self).toOpaque()
        guard let tap = CGEvent.tapCreate(tap: .cghidEventTap, place: .headInsertEventTap,
                                          options: .defaultTap, eventsOfInterest: moved,
                                          callback: { _, type, event, context in
            guard let context else { return Unmanaged.passUnretained(event) }
            let hold = Unmanaged<CursorHold>.fromOpaque(context).takeUnretainedValue()
            if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                if let tap = hold.tap { CGEvent.tapEnable(tap: tap, enable: true) }
            }
            if type == .mouseMoved && hold.active { return nil }
            return Unmanaged.passUnretained(event)
        }, userInfo: context) else { return false }
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        self.tap = tap
        self.source = source
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        return true
    }

    func remove() {
        if let source { CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes) }
        if let tap { CFMachPortInvalidate(tap) }
        active = false
        source = nil
        tap = nil
    }
}
