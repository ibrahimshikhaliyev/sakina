import AppKit

/// The app's name and its mark, "Still water": a crescent over calm water and its reflection (sakina, stillness).
/// The same geometry draws the app icon (scripts/make_icon.swift) and the Android icons (ic_launcher_foreground.xml).
enum Brand {
    static let name = "Sakina"

    /// The mark as one path on the 108-unit icon grid (y down, like the Android drawables), scaled by [scale]
    /// around the grid's centre. Bigger [lineWidth] makes the reflection read at small sizes.
    static func markPath(scale k: CGFloat = 1.12, lineWidth: CGFloat = 3.1) -> NSBezierPath {
        let place = { (x: CGFloat, y: CGFloat) in NSPoint(x: 54 + k * (x - 54), y: 54 + k * (y - 60)) }
        let path = NSBezierPath()

        // The crescent: the edge of the outer circle that lies outside the inner one, then back along the inner circle.
        let o = NSPoint(x: 54, y: 44), outer: CGFloat = 13.5
        let i = NSPoint(x: 59.5, y: 39.5), inner: CGFloat = 11.5
        let d = hypot(i.x - o.x, i.y - o.y)
        let towardInner = atan2(i.y - o.y, i.x - o.x)
        let half = acos((d * d + outer * outer - inner * inner) / (2 * d) / outer)
        let steps = 96
        for n in 0...steps {
            let a = towardInner + half + (2 * .pi - 2 * half) * CGFloat(n) / CGFloat(steps)
            let p = place(o.x + outer * cos(a), o.y + outer * sin(a))
            n == 0 ? path.move(to: p) : path.line(to: p)
        }
        let first = towardInner + half, last = towardInner - half
        var from = atan2(o.y + outer * sin(last) - i.y, o.x + outer * cos(last) - i.x)
        let to = atan2(o.y + outer * sin(first) - i.y, o.x + outer * cos(first) - i.x)
        while from < to { from += 2 * .pi } // go the way that faces the outer circle's centre
        for n in 1...steps {
            let a = from + (to - from) * CGFloat(n) / CGFloat(steps)
            path.line(to: place(i.x + inner * cos(a), i.y + inner * sin(a)))
        }
        path.close()

        // The reflection: three lines with round ends, shorter as they go down.
        for (y, length) in [(66.0, 25.0), (73.0, 13.0), (79.5, 6.5)] as [(CGFloat, CGFloat)] {
            let left = place(54 - length, y), right = place(54 + length, y)
            let w = lineWidth * k
            path.append(NSBezierPath(roundedRect: NSRect(x: left.x - w / 2, y: left.y - w / 2, width: right.x - left.x + w, height: w),
                                     xRadius: w / 2, yRadius: w / 2))
        }
        return path
    }

    /// The menu bar icon: the mark alone, as a template image, with bolder lines to read at 16 points.
    static let menuBarImage: NSImage = {
        let image = NSImage(size: NSSize(width: 17, height: 16), flipped: true) { rect in
            let path = markPath(lineWidth: 4.6)
            // The bold mark spans x 23.7…84.3 and y 21…78 on the grid; fit that into the image.
            let s = rect.height / 58
            path.transform(using: AffineTransform(m11: s, m12: 0, m21: 0, m22: s,
                                                  tX: rect.midX - 54 * s, tY: rect.minY - 20.5 * s))
            NSColor.black.setFill()
            path.fill()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = name
        return image
    }()
}
