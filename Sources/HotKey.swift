import AppKit
import Carbon.HIToolbox

/// The keyboard shortcut choices for pressing Done.
enum DoneShortcut: String, CaseIterable {
    case controlOptionD = "ctrl-opt-d"
    case optionSpace = "opt-space"
    case controlOptionReturn = "ctrl-opt-return"
    case shiftCommandD = "shift-cmd-d"
    case off = "off"

    /// Short form shown on the Done button, e.g. "⌃⌥D".
    var symbol: String {
        switch self {
        case .controlOptionD: return "⌃⌥D"
        case .optionSpace: return "⌥Space"
        case .controlOptionReturn: return "⌃⌥↩"
        case .shiftCommandD: return "⇧⌘D"
        case .off: return ""
        }
    }

    /// Longer form shown in the menu. Key names are the same in every language; only "Off" changes.
    func menuTitle(_ s: Strings) -> String {
        switch self {
        case .controlOptionD: return "⌃⌥D  (Control-Option-D)"
        case .optionSpace: return "⌥Space  (Option-Space)"
        case .controlOptionReturn: return "⌃⌥↩  (Control-Option-Return)"
        case .shiftCommandD: return "⇧⌘D  (Shift-Command-D)"
        case .off: return s.shortcutOff
        }
    }

    /// The physical key, so the shortcut works the same with any keyboard layout (English, Russian, …).
    fileprivate var keyCode: UInt32? {
        switch self {
        case .controlOptionD, .shiftCommandD: return UInt32(kVK_ANSI_D)
        case .optionSpace: return UInt32(kVK_Space)
        case .controlOptionReturn: return UInt32(kVK_Return)
        case .off: return nil
        }
    }

    fileprivate var modifiers: UInt32 {
        switch self {
        case .controlOptionD, .controlOptionReturn: return UInt32(controlKey | optionKey)
        case .optionSpace: return UInt32(optionKey)
        case .shiftCommandD: return UInt32(shiftKey | cmdKey)
        case .off: return 0
        }
    }
}

/// A system-wide keyboard shortcut that works while you're typing in any app.
///
/// Uses Carbon's `RegisterEventHotKey`, which needs no Accessibility permission.
/// `ReminderController` registers it only while the card is on screen.
@MainActor
final class GlobalHotKey {
    var onPress: (() -> Void)?

    private var hotKeyRef: EventHotKeyRef?
    private var handlerRef: EventHandlerRef?

    init() {
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard),
                                      eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, userData in
            guard let userData else { return OSStatus(eventNotHandledErr) }
            let hotKey = Unmanaged<GlobalHotKey>.fromOpaque(userData).takeUnretainedValue()
            MainActor.assumeIsolated { hotKey.onPress?() }
            return noErr
        }, 1, &eventType, Unmanaged.passUnretained(self).toOpaque(), &handlerRef)
    }

    /// Starts listening for `shortcut` (replacing any previous one).
    /// Returns false if the shortcut can't be used, e.g. another app already uses it.
    @discardableResult
    func register(_ shortcut: DoneShortcut) -> Bool {
        unregister()
        guard let keyCode = shortcut.keyCode else { return true }
        let id = EventHotKeyID(signature: OSType(0x5A4B_5254), id: 1) // "ZKRT"
        let status = RegisterEventHotKey(keyCode, shortcut.modifiers, id,
                                         GetApplicationEventTarget(), 0, &hotKeyRef)
        if status != noErr { hotKeyRef = nil }
        return status == noErr
    }

    func unregister() {
        if let hotKeyRef { UnregisterEventHotKey(hotKeyRef) }
        hotKeyRef = nil
    }
}
