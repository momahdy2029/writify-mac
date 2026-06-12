import Foundation
import Speech
import AVFoundation

enum SpeechRecognitionState {
    case idle
    case initializing
    case listening
    case stopping
    case error
}

@MainActor
final class SpeechService: ObservableObject {
    static let shared = SpeechService()

    @Published var state: SpeechRecognitionState = .idle
    @Published var currentTranscript: String = ""
    @Published var partialTranscript: String = ""
    @Published var errorMessage: String?

    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var audioEngine: AVAudioEngine?

    private var primaryLanguage: String = "en-US"
    private var secondaryLanguage: String = "ar-EG"
    private var useDualLanguage: Bool = false

    private var secondaryRecognizer: SFSpeechRecognizer?
    private var secondaryRequest: SFSpeechAudioBufferRecognitionRequest?
    private var secondaryTask: SFSpeechRecognitionTask?
    private var secondaryEngine: AVAudioEngine?
    private var secondaryTranscript: String = ""

    var isActive: Bool {
        state == .listening || state == .initializing
    }

    private init() {}

    func requestPermissions() async -> Bool {
        guard SFSpeechRecognizer.authorizationStatus() == .notDetermined else {
            return SFSpeechRecognizer.authorizationStatus() == .authorized
        }
        let authorized = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }

        if authorized {
            let micGranted = await requestMicrophonePermission()
            return micGranted
        }
        return false
    }

    private func requestMicrophonePermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVCaptureDevice.requestAccess(for: .audio) { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    func configure(primary: String, secondary: String, dual: Bool) {
        primaryLanguage = primary
        secondaryLanguage = secondary
        useDualLanguage = dual
    }

    func startRecognition() async {
        guard state == .idle else { return }

        let authorized = await requestPermissions()
        guard authorized else {
            errorMessage = "Speech recognition or microphone permission denied"
            state = .error
            return
        }

        state = .initializing
        currentTranscript = ""
        partialTranscript = ""
        secondaryTranscript = ""
        errorMessage = nil

        do {
            try startPrimaryRecognition()

            if useDualLanguage {
                try startSecondaryRecognition()
            }

            state = .listening
        } catch {
            errorMessage = error.localizedDescription
            state = .error
            stopRecognition()
        }
    }

    private func startPrimaryRecognition() throws {
        let locale = Locale(identifier: primaryLanguage)
        guard let recognizer = SFSpeechRecognizer(locale: locale) else {
            throw SpeechError.unsupportedLanguage(primaryLanguage)
        }
        self.speechRecognizer = recognizer

        let audioEngine = AVAudioEngine()
        self.audioEngine = audioEngine

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = false
        self.recognitionRequest = request

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            request.append(buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()

        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            Task { @MainActor in
                self?.handlePrimaryResult(result, error: error)
            }
        }
    }

    private func startSecondaryRecognition() throws {
        let locale = Locale(identifier: secondaryLanguage)
        guard let recognizer = SFSpeechRecognizer(locale: locale) else {
            return
        }
        self.secondaryRecognizer = recognizer

        let engine = AVAudioEngine()
        self.secondaryEngine = engine

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = false
        self.secondaryRequest = request

        let inputNode = engine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            request.append(buffer)
        }

        engine.prepare()
        try engine.start()

        secondaryTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            Task { @MainActor in
                self?.handleSecondaryResult(result, error: error)
            }
        }
    }

    private func handlePrimaryResult(_ result: SFSpeechRecognitionResult?, error: Error?) {
        if let error = error {
            if state == .listening {
                errorMessage = error.localizedDescription
            }
            return
        }

        guard let result = result else { return }

        if result.isFinal {
            let text = result.bestTranscription.formattedString
            if !text.isEmpty {
                if !currentTranscript.isEmpty && !currentTranscript.hasSuffix(" ") {
                    currentTranscript += " "
                }
                currentTranscript += text
            }
            partialTranscript = ""
        } else {
            partialTranscript = result.bestTranscription.formattedString
        }
    }

    private func handleSecondaryResult(_ result: SFSpeechRecognitionResult?, error: Error?) {
        if let error = error { return }
        guard let result = result else { return }

        if result.isFinal {
            let secondaryText = result.bestTranscription.formattedString
            let primaryText = currentTranscript

            if useDualLanguage && !secondaryText.isEmpty && primaryText.isEmpty {
                if !currentTranscript.isEmpty && !currentTranscript.hasSuffix(" ") {
                    currentTranscript += " "
                }
                currentTranscript += secondaryText
            }
        }
    }

    func stopRecognition() {
        state = .stopping

        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()

        recognitionRequest = nil
        recognitionTask = nil
        audioEngine = nil

        if useDualLanguage {
            secondaryEngine?.stop()
            secondaryEngine?.inputNode.removeTap(onBus: 0)
            secondaryRequest?.endAudio()
            secondaryTask?.cancel()

            secondaryRequest = nil
            secondaryTask = nil
            secondaryEngine = nil
        }

        state = .idle
    }

    func clearTranscript() {
        currentTranscript = ""
        partialTranscript = ""
    }

    func getFullTranscript() -> String {
        if partialTranscript.isEmpty {
            return currentTranscript
        }
        let base = currentTranscript.isEmpty ? "" : currentTranscript + " "
        return base + partialTranscript
    }

    enum SpeechError: LocalizedError {
        case unsupportedLanguage(String)
        case notAuthorized

        var errorDescription: String? {
            switch self {
            case .unsupportedLanguage(let lang): return "Speech recognition not available for \(lang)"
            case .notAuthorized: return "Speech recognition not authorized"
            }
        }
    }
}
