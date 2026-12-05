import Foundation

enum Edge: Int, CaseIterable {
    case left, right, top, bottom

    var horizontal: Bool { self == .top || self == .bottom }
}

enum BottomMode: String, CaseIterable, Identifiable {
    case youtube = "YouTube"
    case tracks = "Media tracks"
    case off = "Off"

    var id: Self { self }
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
    case step(Edge, Int)
    case mute
}

struct GestureEngine {
    private struct Contact {
        let start: TouchFrame
        let edge: Edge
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

    mutating func reset() {
        state = .idle
        cornerTap = nil
    }

    mutating func receive(_ frame: TouchFrame, width: Double, bottom: BottomMode,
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
            guard canStart, let edge = edgeAt(frame, width: width, bottom: bottom) else {
                cancel()
                return nil
            }
            state = .tracking(Contact(start: frame, edge: edge, anchor: axis(frame, edge)))
            return nil
        case .waitForLift:
            return nil
        case .tracking(var contact):
            guard contact.start.device == frame.device, contact.start.finger == frame.finger, canStart,
                  contact.edge != .bottom || bottom != .off else {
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
            switch (contact.edge, bottom) {
            case (.bottom, .tracks): step = 0.18
            case (.bottom, .youtube): step = 0.085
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
            if contact.edge == .bottom && bottom == .tracks {
                state = .waitForLift
                return .step(.bottom, direction)
            }
            contact.isSliding = true
            contact.anchor += Double(steps * direction) * step
            state = .tracking(contact)
            return .step(contact.edge, direction * steps)
        }
    }

    private func axis(_ frame: TouchFrame, _ edge: Edge) -> Double {
        edge.horizontal ? frame.x : frame.y
    }

    private func edgeAt(_ frame: TouchFrame, width: Double, bottom: BottomMode) -> Edge? {
        let distances: [(Edge, Double)] = [
            (.left, frame.x), (.right, 1 - frame.x),
            (.top, 1 - frame.y), (.bottom, frame.y)
        ]
        return distances
            .filter { $0.1 <= width && ($0.0 != .bottom || bottom != .off) }
            .min { $0.1 < $1.1 }?.0
    }
}
