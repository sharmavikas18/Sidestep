import Foundation

private struct GestureCheck {
    private var engine = GestureEngine()
    private var time = 0.0
    var sliding: Bool { engine.isSliding }

    mutating func send(_ x: Double = 0, _ y: Double = 0, count: Int = 1,
                       finger: Int32 = 1, bottom: BottomMode = .youtube,
                       allowed: Bool = true, mute: Bool = true,
                       delay: Double = 0.01) -> GestureAction? {
        time += delay
        let frame = TouchFrame(device: 1, count: count, finger: finger, x: x, y: y, time: time)
        return engine.receive(frame, width: 0.09, bottom: bottom,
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
    expect(check.send(0.98, 0.36), .step(.right, 2))
}

// Recognize a downward volume slide.
do {
    var check = GestureCheck()
    _ = check.send(0.98, 0.70)
    expect(check.send(0.98, 0.60), .step(.right, -2))
}

// Track direction changes within a volume slide.
do {
    var check = GestureCheck()
    _ = check.send(0.98, 0.25)
    _ = check.send(0.98, 0.36)
    expect(check.send(0.98, 0.27), .step(.right, -1))
}

// Recognize a screen brightness increase on the left edge.
do {
    var check = GestureCheck()
    _ = check.send(0.02, 0.36)
    expect(check.send(0.02, 0.46), .step(.left, 2))
}

// Recognize a screen brightness decrease on the left edge.
do {
    var check = GestureCheck()
    _ = check.send(0.02, 0.68)
    expect(check.send(0.02, 0.60), .step(.left, -1))
}

// Recognize a keyboard light increase on the top edge.
do {
    var check = GestureCheck()
    _ = check.send(0.40, 0.98)
    expect(check.send(0.50, 0.98), .step(.top, 2))
}

// Recognize a keyboard light decrease on the top edge.
do {
    var check = GestureCheck()
    _ = check.send(0.60, 0.98)
    expect(check.send(0.50, 0.98), .step(.top, -2))
}

// Recognize forward seeking on the bottom edge.
do {
    var check = GestureCheck()
    _ = check.send(0.30, 0.02)
    expect(check.send(0.48, 0.02), .step(.bottom, 2))
}

// Recognize backward seeking on the bottom edge.
do {
    var check = GestureCheck()
    _ = check.send(0.51, 0.02)
    expect(check.send(0.33, 0.02), .step(.bottom, -2))
}

// Cancel bottom-edge tracking when the browser leaves the foreground.
do {
    var check = GestureCheck()
    _ = check.send(0.30, 0.02)
    _ = check.send(0.48, 0.02)
    expect(check.send(0.69, 0.02, bottom: .off), nil)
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
    expect(check.send(0.51, 0.03, bottom: .tracks), .step(.bottom, 1))
}

// Recognize a swipe to the previous media track.
do {
    var check = GestureCheck()
    _ = check.send(0.72, 0.03, bottom: .tracks)
    expect(check.send(0.43, 0.03, bottom: .tracks), .step(.bottom, -1))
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

