import Foundation
import CoreFoundation
import Darwin

private typealias ContactCallback = @convention(c) (
    UnsafeRawPointer?, UnsafeRawPointer?, Int32, Double, Int32
) -> Int32
private typealias ListDevices = @convention(c) () -> Unmanaged<CFArray>?
private typealias ChangeCallback = @convention(c) (UnsafeRawPointer, ContactCallback) -> Void
private typealias StartDevice = @convention(c) (UnsafeRawPointer, Int32) -> Int32
private typealias StopDevice = @convention(c) (UnsafeRawPointer) -> Void
private typealias DeviceProperty = @convention(c) (UnsafeRawPointer) -> Bool
private typealias SensorDimensions = @convention(c) (
    UnsafeRawPointer, UnsafeMutablePointer<Int32>, UnsafeMutablePointer<Int32>
) -> Int32

enum TrackpadStatus: String {
    case ready, unavailable, permissionRequired
}

extension TouchFrame {
    init(device: UInt, rawContacts: UnsafeRawPointer?, rawCount: Int, time: TimeInterval) {
        self.init(device: device, count: 0, finger: 0, x: 0, y: 0, time: time)
        guard let rawContacts else { return }
        for index in 0..<rawCount {
            let contact = rawContacts.advanced(by: index * 96)
            let phase = contact.load(fromByteOffset: 20, as: Int32.self)
            // 3 and 4 are make-touch and touching. In-range and lift frames can still have coordinates.
            guard phase == 3 || phase == 4 else { continue }
            count += 1
            if count == 1 {
                // The path ID is stable until lift. The classified finger ID at offset 24 can change.
                finger = contact.load(fromByteOffset: 16, as: Int32.self)
                x = Double(contact.load(fromByteOffset: 32, as: Float.self))
                y = Double(contact.load(fromByteOffset: 36, as: Float.self))
            }
        }
    }
}

private let contacts: ContactCallback = { device, data, count, timestamp, _ in
    guard let device, (0...32).contains(count) else { return 0 }
    let frame = TouchFrame(device: UInt(bitPattern: device), rawContacts: data,
                           rawCount: Int(count), time: timestamp)
    let receivedAt = ProcessInfo.processInfo.systemUptime
    DispatchQueue.main.async { Trackpad.route(frame, receivedAt: receivedAt) }
    return 0 // Keep macOS's own trackpad gesture recognition active.
}

final class Trackpad {
    private static weak var owner: Trackpad?
    private let library = dlopen(
        "/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport",
        RTLD_NOW | RTLD_LOCAL
    )
    private var devices: CFArray?
    private var device: UnsafeRawPointer?
    private var resumedAt = 0.0
    var onFrame: ((TouchFrame) -> Void)?

    static func route(_ frame: TouchFrame, receivedAt: Double) {
        guard let owner, let device = owner.device, UInt(bitPattern: device) == frame.device,
              receivedAt >= owner.resumedAt else { return }
        owner.onFrame?(frame)
    }

    func start() -> TrackpadStatus {
        if device != nil { return .ready }
        guard let list = symbol("MTDeviceCreateList", as: ListDevices.self),
              let register = symbol("MTRegisterContactFrameCallback", as: ChangeCallback.self),
              let start = symbol("MTDeviceStart", as: StartDevice.self),
              let array = list()?.takeRetainedValue(), CFArrayGetCount(array) > 0 else { return .unavailable }
        let available = (0..<CFArrayGetCount(array)).compactMap { CFArrayGetValueAtIndex(array, $0) }
        let builtIn = symbol("MTDeviceIsBuiltIn", as: DeviceProperty.self)
        let dimensions = symbol("MTDeviceGetSensorDimensions", as: SensorDimensions.self)
        let surfaces = available.filter { candidate in
            guard let dimensions else { return true }
            var rows: Int32 = 0
            var columns: Int32 = 0
            return dimensions(candidate, &rows, &columns) == 0 && min(rows, columns) >= 10
        }
        guard let selected = surfaces.first(where: { builtIn?($0) ?? false }) ?? surfaces.first else {
            return .unavailable
        }
        devices = array
        device = selected
        resumedAt = ProcessInfo.processInfo.systemUptime
        Self.owner = self
        register(selected, contacts)
        let status = start(selected, 0)
        if status == 0 { return .ready }
        stop()
        return UInt32(bitPattern: status) == 0xe00002e2 ? .permissionRequired : .unavailable
    }

    func stop() {
        guard let device else { return }
        self.device = nil
        symbol("MTUnregisterContactFrameCallback", as: ChangeCallback.self)?(device, contacts)
        symbol("MTDeviceStop", as: StopDevice.self)?(device)
        devices = nil
    }

    private func symbol<T>(_ name: String, as type: T.Type) -> T? {
        guard let library, let address = dlsym(library, name) else { return nil }
        return unsafeBitCast(address, to: type)
    }
}
