// Renders the app icon: the Sakina mark ("Still water", drawn by Sources/Brand.swift) in gold on a night-navy tile.
// build.sh compiles it together with Brand.swift, so the icon and the menu bar mark share one geometry:
//   swiftc -parse-as-library scripts/make_icon.swift Sources/Brand.swift -o build/make_icon
//   build/make_icon <output.png>            the 1024×1024 Mac icon
//   build/make_icon <output.png> --android  a 512×512 picture of the Android launcher icon (for the README)
import AppKit

@main
struct MakeIcon {
    static func main() throws {
        let output = CommandLine.arguments[1]
        let android = CommandLine.arguments.contains("--android")
        let size = android ? 512 : 1024

        guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size,
                                         bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                         colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else {
            fatalError("Could not create bitmap")
        }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

        // The Mac tile sits inside the canvas with room for its shadow and shows 92 units of the 108-unit icon grid.
        // Android launchers show the middle 72 units, edge to edge.
        let canvas = NSRect(x: 0, y: 0, width: size, height: size)
        let tileRect = android ? canvas.insetBy(dx: 24, dy: 24) : canvas.insetBy(dx: 100, dy: 100)
        let radius = android ? tileRect.width * 0.23 : 185
        let tile = NSBezierPath(roundedRect: tileRect, xRadius: radius, yRadius: radius)
        let s = tileRect.width / (android ? 72 : 92)
        // Grid (y down) to image (y up), with the grid's centre on the tile's centre.
        let grid = AffineTransform(m11: s, m12: 0, m21: 0, m22: -s, tX: tileRect.midX - 54 * s, tY: tileRect.midY + 54 * s)
        func point(_ x: CGFloat, _ y: CGFloat) -> NSPoint { grid.transform(NSPoint(x: x, y: y)) }

        if !android { // soft drop shadow under the tile
            NSGraphicsContext.saveGraphicsState()
            let shadow = NSShadow()
            shadow.shadowColor = NSColor.black.withAlphaComponent(0.35)
            shadow.shadowBlurRadius = 24
            shadow.shadowOffset = NSSize(width: 0, height: -10)
            shadow.set()
            NSColor.black.setFill()
            tile.fill()
            NSGraphicsContext.restoreGraphicsState()
        }

        func rgb(_ hex: Int, _ alpha: CGFloat = 1) -> NSColor {
            NSColor(srgbRed: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
                    blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
        }

        // The night: deep navy, lighter at the top, with a soft indigo wash in the middle (as on Android).
        NSGradient(starting: rgb(0x22325F), ending: rgb(0x080C18))!.draw(in: tile, angle: -90)
        NSGradient(starting: rgb(0x2E4180, 0.55), ending: rgb(0x2E4180, 0))!
            .draw(in: tile, relativeCenterPosition: NSPoint(x: 0, y: 0.1))

        // A soft glow around the moon.
        let glow = point(51.98, 39.89)
        NSGradient(starting: rgb(0xF0D592, 0.36), ending: rgb(0xF0D592, 0))!
            .draw(fromCenter: glow, radius: 0, toCenter: glow, radius: 19.15 * s, options: [])

        // The mark in gold, lighter at the top.
        let mark = Brand.markPath(scale: 1.008, lineWidth: 3.1)
        mark.transform(using: grid)
        NSGradient(starting: rgb(0xF7E2AA), ending: rgb(0xE2BC6C))!.draw(in: mark, angle: -90)

        NSGraphicsContext.restoreGraphicsState()
        guard let png = rep.representation(using: .png, properties: [:]) else { fatalError("PNG encode failed") }
        try png.write(to: URL(fileURLWithPath: output))
    }
}
