import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    var statusBar: StatusBarController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusBar = StatusBarController()

        HotkeyService.shared.onConvert = { Task { @MainActor in
            let text = TextSimulatorService.shared.getClipboardString() ?? ""
            guard !text.isEmpty else { return }
            let result = TextConverterService.shared.convert(text)
            TextSimulatorService.shared.pasteText(result)
        }}

        HotkeyService.shared.onGrammar = { Task { @MainActor in
            let text = TextSimulatorService.shared.getClipboardString() ?? ""
            guard !text.isEmpty else { return }
            let result = try? await GroqService.shared.correctGrammar(text)
            if let result { TextSimulatorService.shared.pasteText(result) }
        }}

        HotkeyService.shared.onTranslate = { Task { @MainActor in
            let text = TextSimulatorService.shared.getClipboardString() ?? ""
            guard !text.isEmpty else { return }
            let result = try? await GroqService.shared.translate(text)
            if let result { TextSimulatorService.shared.pasteText(result) }
        }}

        HotkeyService.shared.onImprove = { Task { @MainActor in
            let text = TextSimulatorService.shared.getClipboardString() ?? ""
            guard !text.isEmpty else { return }
            let result = try? await GroqService.shared.improveWriting(text)
            if let result { TextSimulatorService.shared.pasteText(result) }
        }}

        HotkeyService.shared.onSpeech = { Task { @MainActor in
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
        }}

        HotkeyService.shared.onDirectType = { Task { @MainActor in
            let transcript = SpeechService.shared.getFullTranscript()
            guard !transcript.isEmpty else { return }
            TextSimulatorService.shared.typeText(transcript)
        }}

        HotkeyService.shared.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        HotkeyService.shared.stop()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            for window in sender.windows {
                window.makeKeyAndOrderFront(self)
            }
        }
        return true
    }
}
