import Cocoa
import Carbon

@MainActor
final class HotkeyService {
    static let shared = HotkeyService()

    private var globalMonitor: Any?
    private var localMonitor: Any?

    var onConvert: (() -> Void)?
    var onGrammar: (() -> Void)?
    var onTranslate: (() -> Void)?
    var onImprove: (() -> Void)?
    var onSpeech: (() -> Void)?
    var onDirectType: (() -> Void)?

    private var settings: AppSettings {
        SettingsService.shared.settings
    }

    private init() {}

    func start() {
        stop()
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            self?.handleKeyEvent(event)
        }
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if self?.handleKeyEvent(event) == true {
                return nil
            }
            return event
        }
    }

    func stop() {
        if let monitor = globalMonitor {
            NSEvent.removeMonitor(monitor)
            globalMonitor = nil
        }
        if let monitor = localMonitor {
            NSEvent.removeMonitor(monitor)
            localMonitor = nil
        }
    }

    @discardableResult
    private func handleKeyEvent(_ event: NSEvent) -> Bool {
        let modifiers = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        let keyCode = event.keyCode

        let activeHotkey = HotkeyConfig(keyCode: keyCode, modifiers: modifiers.rawValue)

        if matchesHotkey(activeHotkey, config: settings.convertHotkey) {
            onConvert?()
            return true
        }
        if matchesHotkey(activeHotkey, config: settings.grammarHotkey) {
            onGrammar?()
            return true
        }
        if matchesHotkey(activeHotkey, config: settings.translateHotkey) {
            onTranslate?()
            return true
        }
        if matchesHotkey(activeHotkey, config: settings.improveHotkey) {
            onImprove?()
            return true
        }
        if matchesHotkey(activeHotkey, config: settings.speechHotkey) {
            onSpeech?()
            return true
        }
        if matchesHotkey(activeHotkey, config: settings.directTypeHotkey) {
            onDirectType?()
            return true
        }

        return false
    }

    private func matchesHotkey(_ event: HotkeyConfig, config: HotkeyConfig) -> Bool {
        let eventFlags = NSEvent.ModifierFlags(rawValue: event.modifiers)
        let configFlags = config.modifierFlags
        return event.keyCode == config.keyCode && eventFlags == configFlags
    }
}
