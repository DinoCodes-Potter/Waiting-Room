import AppKit
import Carbon.HIToolbox

/// A keyboard shortcut chosen by the user.
struct Shortcut: Equatable {
    var keyCode: UInt32
    var modifiers: UInt32   // Carbon flags: controlKey, optionKey, cmdKey, shiftKey
    var label: String

    static let standard = Shortcut(keyCode: UInt32(kVK_ANSI_W), modifiers: UInt32(controlKey | optionKey), label: "W")

    var display: String {
        var s = ""
        if modifiers & UInt32(controlKey) != 0 { s += "\u{2303}" }
        if modifiers & UInt32(optionKey) != 0 { s += "\u{2325}" }
        if modifiers & UInt32(shiftKey) != 0 { s += "\u{21E7}" }
        if modifiers & UInt32(cmdKey) != 0 { s += "\u{2318}" }
        return s + label
    }

    init(keyCode: UInt32, modifiers: UInt32, label: String) {
        self.keyCode = keyCode
        self.modifiers = modifiers
        self.label = label
    }

    init(event: NSEvent) {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        var m: UInt32 = 0
        if flags.contains(.control) { m |= UInt32(controlKey) }
        if flags.contains(.option) { m |= UInt32(optionKey) }
        if flags.contains(.shift) { m |= UInt32(shiftKey) }
        if flags.contains(.command) { m |= UInt32(cmdKey) }
        self.init(keyCode: UInt32(event.keyCode), modifiers: m, label: Shortcut.name(for: event))
    }

    private static func name(for event: NSEvent) -> String {
        let special: [Int: String] = [
            kVK_Space: "Space", kVK_Return: "Return", kVK_Tab: "Tab", kVK_Delete: "Delete",
            kVK_LeftArrow: "\u{2190}", kVK_RightArrow: "\u{2192}", kVK_UpArrow: "\u{2191}", kVK_DownArrow: "\u{2193}",
            kVK_F1: "F1", kVK_F2: "F2", kVK_F3: "F3", kVK_F4: "F4", kVK_F5: "F5", kVK_F6: "F6",
            kVK_F7: "F7", kVK_F8: "F8", kVK_F9: "F9", kVK_F10: "F10", kVK_F11: "F11", kVK_F12: "F12",
        ]
        if let n = special[Int(event.keyCode)] { return n }
        return (event.charactersIgnoringModifiers ?? "?").uppercased()
    }

    private static let key = "shortcut"

    static func load() -> Shortcut {
        guard let d = UserDefaults.standard.dictionary(forKey: key),
              let code = d["code"] as? Int, let mods = d["mods"] as? Int, let label = d["label"] as? String
        else { return .standard }
        return Shortcut(keyCode: UInt32(code), modifiers: UInt32(mods), label: label)
    }

    func save() {
        UserDefaults.standard.set(["code": Int(keyCode), "mods": Int(modifiers), "label": label], forKey: Shortcut.key)
    }
}

/// A system-wide keyboard shortcut. Unlike an NSEvent global monitor, this needs no
/// extra permission.
final class HotKey {
    private var ref: EventHotKeyRef?
    private static var action: (() -> Void)?
    private static var installed = false

    init(shortcut: Shortcut, action: @escaping () -> Void) {
        HotKey.action = action
        if !HotKey.installed {
            HotKey.installed = true
            var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard),
                                     eventKind: UInt32(kEventHotKeyPressed))
            InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
                DispatchQueue.main.async { HotKey.action?() }
                return noErr
            }, 1, &spec, nil, nil)
        }
        _ = register(shortcut)
    }

    /// Moves the shortcut. Returns false, leaving nothing registered, if the system refuses it.
    @discardableResult
    func register(_ shortcut: Shortcut) -> Bool {
        if let ref { UnregisterEventHotKey(ref); self.ref = nil }
        let id = EventHotKeyID(signature: OSType(0x5752_4B59), id: 1)
        let status = RegisterEventHotKey(shortcut.keyCode, shortcut.modifiers, id,
                                         GetApplicationEventTarget(), 0, &ref)
        return status == noErr
    }
}
