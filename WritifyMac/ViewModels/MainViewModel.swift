import SwiftUI
import Combine

enum AppView: String, CaseIterable {
    case home = "Home"
    case converter = "Converter"
    case speech = "Speech"
    case settings = "Settings"
}

@MainActor
final class MainViewModel: ObservableObject {
    @Published var selectedView: AppView = .home
    @Published var inputText: String = ""
    @Published var outputText: String = ""
    @Published var isProcessing: Bool = false
    @Published var selectedTone: GroqTone = .default
    @Published var statusMessage: String = "Ready"
    @Published var showError: Bool = false
    @Published var errorMessage: String = ""

    private let textConverter = TextConverterService.shared
    private let groqService = GroqService.shared
    let speechService = SpeechService.shared
    private let textSimulator = TextSimulatorService.shared
    private let settingsService = SettingsService.shared

    init() {
        groqService.loadApiKey()
    }

    func convertText() {
        guard !inputText.isEmpty else { return }
        outputText = textConverter.convert(inputText)
        statusMessage = "Converted"
    }

    func convertAndType() {
        guard !inputText.isEmpty else { return }
        let result = textConverter.convert(inputText)
        textSimulator.typeText(result)
        statusMessage = "Typed converted text"
    }

    func convertClipboard() {
        guard let clipboard = textSimulator.getClipboardString(), !clipboard.isEmpty else {
            statusMessage = "Clipboard is empty"
            return
        }
        let result = textConverter.convert(clipboard)
        textSimulator.pasteText(result)
        statusMessage = "Converted and pasted from clipboard"
    }

    func correctGrammar() async {
        guard !inputText.isEmpty else { return }
        isProcessing = true
        statusMessage = "Correcting grammar..."
        do {
            outputText = try await groqService.correctGrammar(inputText, tone: selectedTone)
            statusMessage = "Grammar corrected"
        } catch {
            showError(error)
        }
        isProcessing = false
    }

    func translate() async {
        guard !inputText.isEmpty else { return }
        isProcessing = true
        statusMessage = "Translating..."
        do {
            outputText = try await groqService.translate(inputText, tone: selectedTone)
            statusMessage = "Translated"
        } catch {
            showError(error)
        }
        isProcessing = false
    }

    func improveWriting() async {
        guard !inputText.isEmpty else { return }
        isProcessing = true
        statusMessage = "Improving writing..."
        do {
            outputText = try await groqService.improveWriting(inputText, tone: selectedTone)
            statusMessage = "Writing improved"
        } catch {
            showError(error)
        }
        isProcessing = false
    }

    func processClipboardGrammar() async {
        guard let clipboard = textSimulator.getClipboardString(), !clipboard.isEmpty else {
            statusMessage = "Clipboard is empty"
            return
        }
        isProcessing = true
        statusMessage = "Processing grammar from clipboard..."
        do {
            let result = try await groqService.correctGrammar(clipboard, tone: selectedTone)
            textSimulator.pasteText(result)
            statusMessage = "Grammar corrected and pasted"
        } catch {
            showError(error)
        }
        isProcessing = false
    }

    func processClipboardTranslate() async {
        guard let clipboard = textSimulator.getClipboardString(), !clipboard.isEmpty else {
            statusMessage = "Clipboard is empty"
            return
        }
        isProcessing = true
        statusMessage = "Translating from clipboard..."
        do {
            let result = try await groqService.translate(clipboard, tone: selectedTone)
            textSimulator.pasteText(result)
            statusMessage = "Translated and pasted"
        } catch {
            showError(error)
        }
        isProcessing = false
    }

    func copyOutput() {
        guard !outputText.isEmpty else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(outputText, forType: .string)
        statusMessage = "Copied to clipboard"
    }

    func pasteOutput() {
        guard !outputText.isEmpty else { return }
        textSimulator.pasteText(outputText)
        statusMessage = "Pasted to active app"
    }

    private func showError(_ error: Error) {
        errorMessage = error.localizedDescription
        showError = true
        statusMessage = "Error"
    }
}
