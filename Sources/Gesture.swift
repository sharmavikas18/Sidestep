import Foundation

enum Edge: String, CaseIterable {
    case left, right, top, bottom

    var horizontal: Bool { self == .top || self == .bottom }
}

enum EdgeAction: String, CaseIterable, Identifiable {
    case volume = "Volume"
    case display = "Screen brightness"
    case keyboard = "Keyboard light"
    case youtube = "YouTube"
    case tracks = "Media tracks"
    case off = "Off"

    var id: Self { self }
}

struct EdgeMappings: Equatable {
    private static let storageKey = "edgeMappings"
    private var values: [Edge: EdgeAction] = [
        .left: .display, .right: .volume, .top: .keyboard, .bottom: .youtube
    ]

    init(defaults: UserDefaults? = nil) {
        guard let defaults else { return }
        // Read legacy per-edge preferences only until a complete layout is saved.
        let saved = defaults.dictionary(forKey: Self.storageKey)
        for edge in Edge.allCases {
            let name = saved == nil ? defaults.string(forKey: edge.rawValue) : saved?[edge.rawValue] as? String
            if let name, let action = EdgeAction(rawValue: name) {
                values[edge] = action
            }
        }
    }

    subscript(edge: Edge) -> EdgeAction {
        get { values[edge] ?? .off }
        set { values[edge] = newValue }
    }

    func save(to defaults: UserDefaults) {
        let layout = Dictionary(uniqueKeysWithValues: Edge.allCases.map { ($0.rawValue, self[$0].rawValue) })
        defaults.set(layout, forKey: Self.storageKey)
    }

    var usesYouTube: Bool { values.values.contains(.youtube) }
}

struct TouchFrame {
    var device: UInt
    var count: Int
    var finger: Int32
    var x: Double
    var y: Double
    var time: TimeInterval
}

enum GestureAction: Equatable {
    case step(EdgeAction, Int)
    case mute
}

struct GestureEngine {
    private struct Contact {
        let start: TouchFrame
        let edge: Edge
        let action: EdgeAction
        var anchor: Double
        var largestMotion = 0.0
        var isSliding = false
    }

    private enum State {
        case idle, tracking(Contact), waitForLift
    }

    private var state: State = .idle
    private var cornerTap: TouchFrame?
    var isSliding: Bool {
        if case .tracking(let contact) = state { return contact.isSliding }
        return false
    }

    mutating func cancel() {
        state = .waitForLift
        cornerTap = nil
    }

    mutating func mappingsChanged() {
        cornerTap = nil
        if case .tracking = state { cancel() }
    }

    mutating func expireInactiveGesture() {
        // A pause in touch frames does not establish that the finger lifted.
        if case .waitForLift = state { return }
        reset()
    }

    mutating func reset() {
        state = .idle
        cornerTap = nil
    }

    mutating func receive(_ frame: TouchFrame, width: Double, mappings: EdgeMappings,
                          youtubeAvailable: Bool = true,
                          canStart: Bool, muteEnabled: Bool) -> GestureAction? {
        if frame.count == 0 {
            defer { state = .idle }
            guard case .tracking(let contact) = state,
                  contact.start.device == frame.device,
                  !contact.isSliding, contact.largestMotion < 0.025,
                  frame.time - contact.start.time < 0.22,
                  muteEnabled, contact.start.x >= 1 - width, contact.start.y >= 1 - width
            else { return nil }
            if let first = cornerTap, first.device == frame.device,
               frame.time - first.time < 0.37 {
                cornerTap = nil
                return .mute
            }
            cornerTap = frame
            return nil
        }

        guard frame.count == 1, frame.x.isFinite, frame.y.isFinite,
              (-0.1...1.1).contains(frame.x), (-0.1...1.1).contains(frame.y)
        else {
            cancel()
            return nil
        }

        switch state {
        case .idle:
            guard canStart, let edge = edgeAt(frame, width: width) else {
                cancel()
                return nil
            }
            let action = mappings[edge]
            let available = action != .off && (action != .youtube || youtubeAvailable)
            // The corner shortcut is independent of either adjacent slide.
            guard available || (muteEnabled && frame.x >= 1 - width && frame.y >= 1 - width) else {
                cancel()
                return nil
            }
            state = .tracking(Contact(start: frame, edge: edge, action: available ? action : .off,
                                      anchor: axis(frame, edge)))
            return nil
        case .waitForLift:
            return nil
        case .tracking(var contact):
            guard contact.start.device == frame.device, contact.start.finger == frame.finger, canStart,
                  contact.action != .youtube || youtubeAvailable else {
                cancel()
                return nil
            }
            let dx = frame.x - contact.start.x
            let dy = frame.y - contact.start.y
            contact.largestMotion = max(contact.largestMotion, hypot(dx, dy))
            let travel = abs(contact.edge.horizontal ? dx : dy)
            let across = abs(contact.edge.horizontal ? dy : dx)
            if !contact.isSliding && across > 0.055 && across > travel {
                cancel()
                return nil
            }

            let step: Double
            switch contact.action {
            case .off:
                state = .tracking(contact)
                return nil
            case .tracks: step = 0.18
            case .youtube: step = 0.085
            default: step = 0.045
            }

            let axisPosition = axis(frame, contact.edge)
            let delta = axisPosition - contact.anchor
            let steps = min(4, Int(abs(delta) / step))
            guard steps > 0, contact.isSliding || travel > across * 1.3 else {
                state = .tracking(contact)
                return nil
            }

            cornerTap = nil
            let direction = delta > 0 ? 1 : -1
            if contact.action == .tracks {
                state = .waitForLift
                return .step(.tracks, direction)
            }
            contact.isSliding = true
            contact.anchor += Double(steps * direction) * step
            state = .tracking(contact)
            return .step(contact.action, direction * steps)
        }
    }

    private func axis(_ frame: TouchFrame, _ edge: Edge) -> Double {
        edge.horizontal ? frame.x : frame.y
    }

    private func edgeAt(_ frame: TouchFrame, width: Double) -> Edge? {
        let distances: [(Edge, Double)] = [
            (.left, frame.x), (.right, 1 - frame.x),
            (.top, 1 - frame.y), (.bottom, frame.y)
        ]
        return distances
            .filter { $0.1 <= width }
            .min { $0.1 < $1.1 }?.0
    }
}
