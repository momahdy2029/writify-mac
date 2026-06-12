import Foundation
import AppKit
import Carbon

struct SpeechLanguage: Codable, Identifiable, Hashable {
    var id: String { code }
    let code: String
    let displayName: String
    var isRTL: Bool

    static let defaults: [SpeechLanguage] = [
        SpeechLanguage(code: "en-US", displayName: "English (US)", isRTL: false),
        SpeechLanguage(code: "en-GB", displayName: "English (UK)", isRTL: false),
        SpeechLanguage(code: "ar-EG", displayName: "Arabic (Egypt)", isRTL: true),
        SpeechLanguage(code: "ar-SA", displayName: "Arabic (Saudi)", isRTL: true),
        SpeechLanguage(code: "fr-FR", displayName: "French", isRTL: false),
        SpeechLanguage(code: "de-DE", displayName: "German", isRTL: false),
        SpeechLanguage(code: "es-ES", displayName: "Spanish", isRTL: false),
        SpeechLanguage(code: "it-IT", displayName: "Italian", isRTL: false),
        SpeechLanguage(code: "pt-BR", displayName: "Portuguese (Brazil)", isRTL: false),
        SpeechLanguage(code: "ru-RU", displayName: "Russian", isRTL: false),
        SpeechLanguage(code: "zh-CN", displayName: "Chinese (Simplified)", isRTL: false),
        SpeechLanguage(code: "ja-JP", displayName: "Japanese", isRTL: false),
        SpeechLanguage(code: "ko-KR", displayName: "Korean", isRTL: false),
        SpeechLanguage(code: "hi-IN", displayName: "Hindi", isRTL: false),
        SpeechLanguage(code: "tr-TR", displayName: "Turkish", isRTL: false),
    ]
}

struct HotkeyConfig: Codable, Equatable, Sendable {
    var keyCode: UInt16
    var modifiers: UInt

    private static let ctrlOpt = NSEvent.ModifierFlags.control.union(.option).rawValue

    static let convert = HotkeyConfig(keyCode: 0x25, modifiers: ctrlOpt)
    static let grammar = HotkeyConfig(keyCode: 0x05, modifiers: ctrlOpt)
    static let translate = HotkeyConfig(keyCode: 0x11, modifiers: ctrlOpt)
    static let improve = HotkeyConfig(keyCode: 0x22, modifiers: ctrlOpt)
    static let speech = HotkeyConfig(keyCode: 0x01, modifiers: ctrlOpt)
    static let directType = HotkeyConfig(keyCode: 0x02, modifiers: ctrlOpt)

    var modifierFlags: NSEvent.ModifierFlags {
        NSEvent.ModifierFlags(rawValue: modifiers)
    }

    var displayString: String {
        var parts: [String] = []
        let flags = modifierFlags
        if flags.contains(.control) { parts.append("⌃") }
        if flags.contains(.option) { parts.append("⌥") }
        if flags.contains(.shift) { parts.append("⇧") }
        if flags.contains(.command) { parts.append("⌘") }
        parts.append(keyCodeToString(keyCode))
        return parts.joined()
    }

    private func keyCodeToString(_ code: UInt16) -> String {
        switch code {
        case 0x00: return "A"
        case 0x01: return "S"
        case 0x02: return "D"
        case 0x03: return "F"
        case 0x04: return "H"
        case 0x05: return "G"
        case 0x06: return "Z"
        case 0x07: return "X"
        case 0x08: return "C"
        case 0x09: return "V"
        case 0x0B: return "B"
        case 0x0C: return "Q"
        case 0x0D: return "W"
        case 0x0E: return "E"
        case 0x0F: return "R"
        case 0x10: return "Y"
        case 0x11: return "T"
        case 0x12: return "1"
        case 0x13: return "2"
        case 0x14: return "3"
        case 0x15: return "4"
        case 0x16: return "6"
        case 0x17: return "5"
        case 0x18: return "="
        case 0x19: return "9"
        case 0x1A: return "7"
        case 0x1B: return "-"
        case 0x1C: return "8"
        case 0x1D: return "0"
        case 0x1E: return "]"
        case 0x1F: return "O"
        case 0x20: return "U"
        case 0x21: return "["
        case 0x22: return "I"
        case 0x23: return "P"
        case 0x24: return "↵"
        case 0x25: return "L"
        case 0x26: return "J"
        case 0x27: return "'"
        case 0x28: return "K"
        case 0x29: return ";"
        case 0x2A: return "\\"
        case 0x2B: return ","
        case 0x2C: return "/"
        case 0x2D: return "N"
        case 0x2E: return "M"
        case 0x2F: return "."
        case 0x30: return "⇥"
        case 0x31: return "Space"
        case 0x33: return "⌫"
        default: return "Key(\(code))"
        }
    }
}

struct AppSettings: Codable, Sendable {
    var convertHotkey: HotkeyConfig = .convert
    var grammarHotkey: HotkeyConfig = .grammar
    var translateHotkey: HotkeyConfig = .translate
    var improveHotkey: HotkeyConfig = .improve
    var speechHotkey: HotkeyConfig = .speech
    var directTypeHotkey: HotkeyConfig = .directType

    var groqApiKey: String = ""
    var theme: String = "Dark"
    var primaryLanguage: String = "en-US"
    var secondaryLanguage: String = "ar-EG"
    var useDualLanguageMode: Bool = false
    var playSound: Bool = true
    var showNotification: Bool = true
    var silenceTimeoutSeconds: Int = 30
    var launchAtLogin: Bool = false
    var showMenuBarIcon: Bool = true

    var allHotkeys: [HotkeyConfig] {
        [convertHotkey, grammarHotkey, translateHotkey, improveHotkey, speechHotkey, directTypeHotkey]
    }
}
