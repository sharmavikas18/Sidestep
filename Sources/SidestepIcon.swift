import AppKit

enum SidestepIcon {
    case active, paused, waiting

    var image: NSImage {
        let image = NSImage(size: NSSize(width: 20, height: 18), flipped: false) { _ in
            NSColor.black.setStroke()
            let outline = NSBezierPath(
                roundedRect: NSRect(x: 2.5, y: 3, width: 15, height: 12), xRadius: 3, yRadius: 3
            )
            outline.lineWidth = 1.4
            outline.stroke()

            let marks = NSBezierPath()
            marks.lineCapStyle = .round
            marks.lineWidth = 1.55
            switch self {
            case .active:
                marks.move(to: NSPoint(x: 14.25, y: 7))
                marks.line(to: NSPoint(x: 14.25, y: 11.4))
                marks.move(to: NSPoint(x: 8.1, y: 6.1))
                marks.line(to: NSPoint(x: 11.4, y: 6.1))
            case .paused:
                for x in [8.3, 11.7] {
                    marks.move(to: NSPoint(x: x, y: 6.6))
                    marks.line(to: NSPoint(x: x, y: 11.4))
                }
            case .waiting:
                marks.move(to: NSPoint(x: 10, y: 9.4))
                marks.line(to: NSPoint(x: 10, y: 11.7))
                marks.move(to: NSPoint(x: 10, y: 6.8))
                marks.line(to: NSPoint(x: 10, y: 6.9))
            }
            marks.stroke()
            return true
        }
        image.isTemplate = true
        return image
    }
}
