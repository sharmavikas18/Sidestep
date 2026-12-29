import Foundation

private struct GestureCheck {
    private var engine = GestureEngine()
    private var time = 0.0
    var sliding: Bool { engine.isSliding }

    mutating func send(_ x: Double = 0, _ y: Double = 0, count: Int = 1,
                       finger: Int32 = 1, bottom: EdgeAction = .youtube, youtubeAvailable: Bool = true,
                       allowed: Bool = true, mute: Bool = true,
                       delay: Double = 0.01) -> GestureAction? {
        time += delay
        let frame = TouchFrame(device: 1, count: count, finger: finger, x: x, y: y, time: time)
        var mappings = EdgeMappings()
        mappings[.bottom] = bottom
        return engine.receive(frame, width: 0.09, mappings: mappings, youtubeAvailable: youtubeAvailable,
                              canStart: allowed, muteEnabled: mute)
    }

    mutating func reset() {
        engine.reset()
    }
}

private func expect(_ actual: GestureAction?, _ expected: GestureAction?,
                    line: UInt = #line) {
    precondition(actual == expected,
                 "Unexpected gesture on line \(line): \(String(describing: actual))")
}

// Recognize an upward volume slide.
do {
    var check = GestureCheck()
    expect(check.send(0.98, 0.25), nil)
    expect(check.send(0.98, 0.36), .step(.volume, 2))
}

// Recognize a downward volume slide.
do {
    var check = GestureCheck()
    _ = check.send(0.98, 0.70)
    expect(check.send(0.98, 0.60), .step(.volume, -2))
}

// Track direction changes within a volume slide.
do {
    var check = GestureCheck()
    _ = check.send(0.98, 0.25)
    _ = check.send(0.98, 0.36)
    expect(check.send(0.98, 0.27), .step(.volume, -1))
}

// Recognize a screen brightness increase on the left edge.
do {
    var check = GestureCheck()
    _ = check.send(0.02, 0.36)
    expect(check.send(0.02, 0.46), .step(.display, 2))
}

// Recognize a screen brightness decrease on the left edge.
do {
    var check = GestureCheck()
    _ = check.send(0.02, 0.68)
    expect(check.send(0.02, 0.60), .step(.display, -1))
}

// Recognize a keyboard light increase on the top edge.
do {
    var check = GestureCheck()
    _ = check.send(0.40, 0.98)
    expect(check.send(0.50, 0.98), .step(.keyboard, 2))
}

// Recognize a keyboard light decrease on the top edge.
do {
    var check = GestureCheck()
    _ = check.send(0.60, 0.98)
    expect(check.send(0.50, 0.98), .step(.keyboard, -2))
}

// Recognize forward seeking on the bottom edge.
do {
    var check = GestureCheck()
    _ = check.send(0.30, 0.02)
    expect(check.send(0.48, 0.02), .step(.youtube, 2))
}

// Recognize backward seeking on the bottom edge.
do {
    var check = GestureCheck()
    _ = check.send(0.51, 0.02)
    expect(check.send(0.33, 0.02), .step(.youtube, -2))
}

// Cancel bottom-edge tracking when the browser leaves the foreground.
do {
    var check = GestureCheck()
    _ = check.send(0.30, 0.02)
    _ = check.send(0.48, 0.02)
    expect(check.send(0.69, 0.02, youtubeAvailable: false), nil)
    precondition(!check.sliding)
}

// Leave the bottom edge idle when it is disabled.
do {
    var check = GestureCheck()
    _ = check.send(0.22, 0.03, bottom: .off)
    expect(check.send(0.55, 0.03, bottom: .off), nil)
}

// Recognize a swipe to the next media track.
do {
    var check = GestureCheck()
    _ = check.send(0.22, 0.03, bottom: .tracks)
    expect(check.send(0.51, 0.03, bottom: .tracks), .step(.tracks, 1))
}

// Recognize a swipe to the previous media track.
do {
    var check = GestureCheck()
    _ = check.send(0.72, 0.03, bottom: .tracks)
    expect(check.send(0.43, 0.03, bottom: .tracks), .step(.tracks, -1))
}

// Skip at most one media track per swipe.
do {
    var check = GestureCheck()
    _ = check.send(0.22, 0.03, bottom: .tracks)
    _ = check.send(0.51, 0.03, bottom: .tracks)
    expect(check.send(0.88, 0.03, bottom: .tracks), nil)
}

// Require the activation modifier before the finger lands.
do {
    var check = GestureCheck()
    _ = check.send(0.98, 0.30, allowed: false)
    expect(check.send(0.98, 0.70, allowed: true), nil)
}

// Cancel a slide when its activation modifier is released.
do {
    var check = GestureCheck()
    _ = check.send(0.98, 0.25)
    _ = check.send(0.98, 0.36)
    expect(check.send(0.98, 0.47, allowed: false), nil)
    precondition(!check.sliding)
}

// Cancel a gesture when a second finger is detected.
do {
    var check = GestureCheck()
    _ = check.send(0.98, 0.30)
    _ = check.send(count: 2)
    expect(check.send(0.98, 0.70), nil)
}

// Reject a contact whose finger identity changes mid-gesture.
do {
    var check = GestureCheck()
    _ = check.send(0.98, 0.30)
    expect(check.send(0.98, 0.70, finger: 2), nil)
}

// Ignore initial movement perpendicular to the starting edge.
do {
    var check = GestureCheck()
    _ = check.send(0.98, 0.28)
    expect(check.send(0.70, 0.30), nil)
    expect(check.send(0.95, 0.70), nil)
}

// Ignore contacts that enter the edge after starting in the center.
do {
    var check = GestureCheck()
    _ = check.send(0.50, 0.50)
    expect(check.send(0.98, 0.53), nil)
    expect(check.send(0.98, 0.70), nil)
}

// Release an active slide when the finger lifts.
do {
    var check = GestureCheck()
    _ = check.send(0.98, 0.25)
    _ = check.send(0.98, 0.36)
    precondition(check.sliding)
    _ = check.send(count: 0)
    precondition(!check.sliding)
}

// Recognize two quick taps in the upper-right corner.
do {
    var check = GestureCheck()
    _ = check.send(0.98, 0.98)
    expect(check.send(count: 0), nil)
    _ = check.send(0.98, 0.98)
    expect(check.send(count: 0), .mute)
}

// Reject a tap pair that exceeds the double-tap interval.
do {
    var check = GestureCheck()
    _ = check.send(0.98, 0.98)
    _ = check.send(count: 0)
    _ = check.send(0.98, 0.98, delay: 0.45)
    expect(check.send(count: 0), nil)
}

// Leave corner taps inactive when corner mute is disabled.
do {
    var check = GestureCheck()
    _ = check.send(0.98, 0.98, mute: false)
    _ = check.send(count: 0, mute: false)
    _ = check.send(0.98, 0.98, mute: false)
    expect(check.send(count: 0, mute: false), nil)
}

// The touch path stays the same while the hardware classifies which finger landed.
private func rawFrame(_ contacts: [(path: Int32, phase: Int32, finger: Int32, x: Float, y: Float)],
                      time: Double) -> TouchFrame {
    let bytes = UnsafeMutableRawPointer.allocate(byteCount: 96 * max(1, contacts.count), alignment: 8)
    defer { bytes.deallocate() }
    for (index, contact) in contacts.enumerated() {
        let base = bytes.advanced(by: 96 * index)
        base.storeBytes(of: contact.path, toByteOffset: 16, as: Int32.self)
        base.storeBytes(of: contact.phase, toByteOffset: 20, as: Int32.self)
        base.storeBytes(of: contact.finger, toByteOffset: 24, as: Int32.self)
        base.storeBytes(of: contact.x, toByteOffset: 32, as: Float.self)
        base.storeBytes(of: contact.y, toByteOffset: 36, as: Float.self)
    }
    return TouchFrame(device: 1, rawContacts: UnsafeRawPointer(bytes), rawCount: contacts.count, time: time)
}

do {
    var gesture = GestureEngine()
    let frames = [
        rawFrame([(7, 1, 0, 0.97, 0.50)], time: 0.01),
        rawFrame([(7, 3, 12, 0.97, 0.51)], time: 0.02),
        rawFrame([(7, 4, 3, 0.98, 0.62)], time: 0.14),
        rawFrame([(7, 6, 4, 0.98, 0.63)], time: 0.15)
    ]
    precondition(frames.map(\.count) == [0, 1, 1, 0])
    precondition(frames[1].finger == frames[2].finger)
    let results = frames.map {
        gesture.receive($0, width: 0.09, mappings: EdgeMappings(), canStart: true, muteEnabled: true)
    }
    precondition(results == [nil, nil, .step(.volume, 2), nil])
    precondition(!gesture.isSliding)
}

do {
    let hoverAndTouch = rawFrame([(2, 2, 0, 0.42, 0.5), (7, 4, 3, 0.98, 0.6)], time: 0.32)
    let twoTouches = rawFrame([(2, 3, 2, 0.42, 0.5), (7, 4, 3, 0.98, 0.6)], time: 0.33)
    precondition(hoverAndTouch.count == 1 && hoverAndTouch.finger == 7)
    precondition(twoTouches.count == 2)
}

// Every action follows its assigned edge, including its step size and direction.
for edge in Edge.allCases {
    for action in EdgeAction.allCases {
        for direction in [-1, 1] {
            var mappings = EdgeMappings()
            mappings[edge] = action
            var engine = GestureEngine()
            let fixed = edge == .left || edge == .bottom ? 0.02 : 0.98
            func slide(_ distance: Double) -> GestureAction? {
                let position = 0.5 + Double(direction) * distance
                let frame = TouchFrame(device: 1, count: 1, finger: 1,
                                       x: edge.horizontal ? position : fixed,
                                       y: edge.horizontal ? fixed : position, time: distance)
                return engine.receive(frame, width: 0.09, mappings: mappings, canStart: true, muteEnabled: true)
            }
            expect(slide(0), nil)
            switch action {
            case .off:
                expect(slide(0.25), nil)
                precondition(!engine.isSliding)
            case .tracks:
                expect(slide(0.1), nil)
                expect(slide(0.2), .step(.tracks, direction))
                expect(slide(0.4), nil)
            case .youtube:
                expect(slide(0.1), .step(.youtube, direction))
            default:
                expect(slide(0.1), .step(action, 2 * direction))
            }
        }
    }
}

do {
    var mappings = EdgeMappings()
    mappings[.top] = .off
    mappings[.right] = .off
    var engine = GestureEngine()
    let results = [1, 0, 1, 0].enumerated().compactMap { index, count in
        engine.receive(TouchFrame(device: 1, count: count, finger: 1, x: 0.98, y: 0.98,
                                  time: Double(index) * 0.05),
                       width: 0.09, mappings: mappings, canStart: true, muteEnabled: true)
    }
    precondition(results == [.mute])
}

do {
    let suite = "SidestepChecks." + UUID().uuidString
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    defaults.set("Media tracks", forKey: "bottom")
    defaults.set("Volume", forKey: "top")
    var mappings = EdgeMappings(defaults: defaults)
    precondition(mappings[.bottom] == .tracks && mappings[.left] == .display)
    precondition(mappings[.top] == .volume)
    mappings[.left] = .tracks
    mappings[.right] = .off
    mappings.save(to: defaults)
    let restored = EdgeMappings(defaults: defaults)
    precondition(restored == mappings)
    precondition(defaults.dictionary(forKey: "edgeMappings")?.count == Edge.allCases.count)
    precondition(defaults.object(forKey: "left") == nil)
    EdgeMappings().save(to: defaults)
    precondition(EdgeMappings(defaults: defaults) == EdgeMappings())
    precondition(defaults.string(forKey: "bottom") == "Media tracks")
}

// Reassign before or after a slide has begun. Only a new contact may use the new action.
for sliding in [false, true] {
    var mappings = EdgeMappings()
    var engine = GestureEngine()
    func touch(_ y: Double, count: Int = 1) -> GestureAction? {
        let frame = TouchFrame(device: 1, count: count, finger: 1, x: 0.02, y: y, time: y)
        return engine.receive(frame, width: 0.09, mappings: mappings, canStart: true, muteEnabled: true)
    }
    expect(touch(0.1), nil)
    if sliding { expect(touch(0.2), .step(.display, 2)) }
    mappings[.left] = .keyboard
    engine.mappingsChanged()
    precondition(!engine.isSliding)
    expect(touch(0.3), nil)
    expect(touch(0.4), nil)
    engine.expireInactiveGesture()
    expect(touch(0.7), nil)
    expect(touch(0.8), nil)
    expect(touch(0.81, count: 0), nil)
    expect(touch(0.82), nil)
    expect(touch(0.92), .step(.keyboard, 2))
}

do {
    var engine = GestureEngine()
    engine.mappingsChanged()
    for y in [0.2, 0.3] {
        let frame = TouchFrame(device: 1, count: 1, finger: 1, x: 0.98, y: y, time: y)
        let action = engine.receive(frame, width: 0.09, mappings: EdgeMappings(), canStart: true, muteEnabled: true)
        expect(action, y == 0.2 ? nil : .step(.volume, 2))
    }
}
