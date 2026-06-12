import AppKit

final class StatusBarController {
    private var statusItem: NSStatusItem

    init() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "character.textbox", accessibilityDescription: "Writify")
            button.image?.size = NSSize(width: 18, height: 18)
        }

        let menu = NSMenu()

        menu.addItem(withTitle: "Open Writify", action: #selector(openApp), keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Convert Clipboard", action: #selector(convertClipboard), keyEquivalent: "")
        menu.addItem(withTitle: "Grammar Fix Clipboard", action: #selector(grammarClipboard), keyEquivalent: "")
        menu.addItem(withTitle: "Translate Clipboard", action: #selector(translateClipboard), keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Start Speech", action: #selector(toggleSpeech), keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Writify", action: #selector(quitApp), keyEquivalent: "q")

        statusItem.menu = menu
    }

    @objc private func openApp() {
        NSApp.activate(ignoringOtherApps: true)
        for window in NSApp.windows {
            window.makeKeyAndOrderFront(nil)
        }
    }

    @objc private func convertClipboard() {
        guard let text = TextSimulatorService.shared.getClipboardString(), !text.isEmpty else { return }
        let result = TextConverterService.shared.convert(text)
        TextSimulatorService.shared.pasteText(result)
    }

    @objc private func grammarClipboard() {
        Task { @MainActor in
            guard let text = TextSimulatorService.shared.getClipboardString(), !text.isEmpty else { return }
            let result = try? await GroqService.shared.correctGrammar(text)
            if let result { TextSimulatorService.shared.pasteText(result) }
        }
    }

    @objc private func translateClipboard() {
        Task { @MainActor in
            guard let text = TextSimulatorService.shared.getClipboardString(), !text.isEmpty else { return }
            let result = try? await GroqService.shared.translate(text)
            if let result { TextSimulatorService.shared.pasteText(result) }
        }
    }

    @objc private func toggleSpeech() {
        Task { @MainActor in
            if SpeechService.shared.isActive {
                SpeechService.shared.stopRecognition()
            } else {
                let settings = SettingsService.shared.settings
                SpeechService.shared.configure(
                    primary: settings.primaryLanguage,
                    secondary: settings.secondaryLanguage,
                    dual: settings.useDualLanguageMode
                )
                await SpeechService.shared.startRecognition()
            }
        }
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}
