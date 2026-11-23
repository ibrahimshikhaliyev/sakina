import AppKit
import SwiftUI

/// The floating card window shared by the reminder card and the pause card: glass (or blur) behind a soft
/// theme-coloured fill, rounded corners, a shadow, and calm ways to come and go.
@MainActor
enum CardPanel {
    /// Matches the system glass on macOS 26 and newer; the blurred fallback uses a slightly smaller radius.
    static var cornerRadius: CGFloat {
        if #available(macOS 26.0, *) { return 22 }
        return 18
    }

    /// A borderless, non-activating floating panel hosting `hosting`. It floats above other windows, shows on every
    /// Space and over full-screen apps, and never takes focus from the app you're working in.
    static func make<V: View>(width: CGFloat, hosting: ClickableHostingView<V>) -> ReminderPanel {
        let bounds = NSRect(x: 0, y: 0, width: width, height: 200)
        let panel = ReminderPanel(contentRect: bounds,
                                  styleMask: [.borderless, .nonactivatingPanel],
                                  backing: .buffered, defer: false)
        panel.isFloatingPanel = true
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.animationBehavior = .none

        hosting.sizingOptions = []
        hosting.autoresizingMask = [.width, .height]

        if #available(macOS 26.0, *) {
            let glass = NSGlassEffectView(frame: bounds)
            glass.cornerRadius = cornerRadius
            glass.autoresizingMask = [.width, .height]
            hosting.frame = glass.bounds
            glass.contentView = hosting
            panel.contentView = glass
        } else {
            let blur = NSVisualEffectView(frame: bounds)
            blur.material = .popover
            blur.blendingMode = .behindWindow
            blur.state = .active
            blur.maskImage = roundedMask(radius: cornerRadius)
            hosting.frame = blur.bounds
            blur.addSubview(hosting)
            panel.contentView = blur
        }
        return panel
    }

    /// The screen with the mouse pointer: that's the one you're looking at.
    static func activeScreen() -> NSScreen {
        let mouse = NSEvent.mouseLocation
        return NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) }
            ?? NSScreen.main ?? NSScreen.screens[0]
    }

    // MARK: Coming and going

    /// Reduce Motion (System Settings → Accessibility → Display): only fades, no sliding, spinning or drawing.
    static var reduceMotion: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }

    /// Brings the panel in at `target`: from `offset` away with a gentle spring and a fade, or with a plain fade
    /// when `reduceMotion` is on.
    static func present(_ panel: NSPanel, at target: NSRect, from offset: CGVector, reduceMotion: Bool) {
        panel.setFrame(reduceMotion ? target : target.offsetBy(dx: offset.dx, dy: offset.dy), display: false)
        panel.alphaValue = 0
        panel.orderFrontRegardless()
        panel.invalidateShadow()
        if reduceMotion {
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = 0.35
                ctx.timingFunction = CAMediaTimingFunction(name: .easeOut)
                panel.animator().alphaValue = 1
            }
        } else {
            SpringSlide.run(panel, to: target.origin)
        }
    }

    /// Fades the panel out (sliding by `offset` too, unless it's zero), orders it out, then calls `completion`.
    static func dismiss(_ panel: NSPanel, by offset: CGVector = .zero, duration: TimeInterval = 0.3,
                        completion: @escaping @MainActor () -> Void) {
        SpringSlide.stop(panel)
        let end = panel.frame.offsetBy(dx: offset.dx, dy: offset.dy)
        NSAnimationContext.runAnimationGroup({ ctx in
            ctx.duration = duration
            ctx.timingFunction = CAMediaTimingFunction(name: .easeIn)
            if offset != .zero { panel.animator().setFrame(end, display: true) }
            panel.animator().alphaValue = 0
        }, completionHandler: {
            Task { @MainActor in
                panel.orderOut(nil)
                completion()
            }
        })
    }

    private static func roundedMask(radius: CGFloat) -> NSImage {
        let edge = radius * 2 + 1
        let image = NSImage(size: NSSize(width: edge, height: edge), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        image.resizingMode = .stretch
        return image
    }
}

/// Moves a window to a point with a gentle spring (it settles with a barely visible overshoot of about 2 %) while
/// fading it in. AppKit's window animations only take Bézier curves, so this steps the frame itself, at display
/// rate, for under a second.
@MainActor
enum SpringSlide {
    /// The spring: like SwiftUI's `.spring(response: 0.55, dampingFraction: 0.78)`.
    nonisolated static let response = 0.55
    nonisolated static let damping = 0.78
    static let duration = 1.0
    static let fadeIn = 0.3

    private static var timers: [ObjectIdentifier: Timer] = [:]

    /// Progress from 0 to 1 after `t` seconds, for a spring released from 0 towards 1.
    nonisolated static func progress(_ t: Double, response: Double = response, damping: Double = damping) -> Double {
        guard t > 0 else { return 0 }
        let w0 = 2 * Double.pi / response
        let wd = w0 * (1 - damping * damping).squareRoot()
        let decay = exp(-damping * w0 * t)
        return 1 - decay * (cos(wd * t) + (damping * w0 / wd) * sin(wd * t))
    }

    static func run(_ window: NSWindow, to target: NSPoint) {
        stop(window)
        let start = window.frame.origin
        let began = Date()
        let id = ObjectIdentifier(window)
        let timer = Timer(timeInterval: 1.0 / 60, repeats: true) { [weak window] timer in
            MainActor.assumeIsolated {
                guard let window else { timer.invalidate(); return }
                let t = Date().timeIntervalSince(began)
                if t >= duration {
                    window.setFrameOrigin(target)
                    window.alphaValue = 1
                    stop(window)
                    return
                }
                let p = progress(t)
                window.setFrameOrigin(NSPoint(x: start.x + (target.x - start.x) * p,
                                              y: start.y + (target.y - start.y) * p))
                let f = min(t / fadeIn, 1)
                window.alphaValue = 1 - (1 - f) * (1 - f) // ease out
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        timers[id] = timer
    }

    static func stop(_ window: NSWindow) {
        timers.removeValue(forKey: ObjectIdentifier(window))?.invalidate()
    }
}

// MARK: - Window plumbing

/// Floating panel that can take clicks without activating the app or stealing focus from your work.
final class ReminderPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

/// Lets the very first click hit a button, even though the app is in the background.
final class ClickableHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

/// The card's own colour on top of the glass: the theme's card colour fading into its page colour, almost opaque,
/// so the theme you picked is what you see, with just a hint of the glass at the edges.
struct CardBackground: View {
    var cornerRadius: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(LinearGradient(colors: [Theme.card, Theme.page], startPoint: .top, endPoint: .bottom))
            .opacity(0.93)
    }
}
