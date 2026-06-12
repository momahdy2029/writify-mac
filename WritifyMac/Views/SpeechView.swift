import SwiftUI

struct SpeechView: View {
    @ObservedObject var viewModel: MainViewModel
    @ObservedObject var settingsService = SettingsService.shared
    @State private var selectedPrimaryLanguage: String = "en-US"
    @State private var selectedSecondaryLanguage: String = "ar-EG"
    @State private var useDualLanguage: Bool = false
    @State private var showPermissionAlert: Bool = false
    @State private var permissionMessage: String = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Speech to Text")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Dictate text using your microphone with support for multiple languages.")
                    .foregroundStyle(.secondary)

                languageConfig

                controls

                transcriptSection

                actions
            }
            .padding(24)
        }
    }

    private var languageConfig: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Language Configuration")
                .font(.headline)

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Primary Language")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Picker("", selection: $selectedPrimaryLanguage) {
                        ForEach(SpeechLanguage.defaults) { lang in
                            Text(lang.displayName).tag(lang.code)
                        }
                    }
                    .labelsHidden()
                }

                if useDualLanguage {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Secondary Language")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Picker("", selection: $selectedSecondaryLanguage) {
                            ForEach(SpeechLanguage.defaults) { lang in
                                Text(lang.displayName).tag(lang.code)
                            }
                        }
                        .labelsHidden()
                    }
                }

                Toggle("Dual Language", isOn: $useDualLanguage)
                    .toggleStyle(.switch)
            }

            if useDualLanguage {
                HStack {
                    Image(systemName: "info.circle")
                        .foregroundStyle(.blue)
                    Text("Runs two recognizers in parallel for seamless multilingual transcription.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var controls: some View {
        HStack(spacing: 16) {
            if viewModel.speechService.isActive {
                Button {
                    viewModel.speechService.stopRecognition()
                } label: {
                    Label("Stop Recording", systemImage: "stop.circle.fill")
                        .foregroundStyle(.red)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            } else {
                Button {
                    Task {
                        viewModel.speechService.configure(
                            primary: selectedPrimaryLanguage,
                            secondary: selectedSecondaryLanguage,
                            dual: useDualLanguage
                        )
                        await viewModel.speechService.startRecognition()
                    }
                } label: {
                    Label("Start Recording", systemImage: "mic.circle.fill")
                        .foregroundStyle(.green)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }

            if viewModel.speechService.isActive {
                Circle()
                    .fill(Color.red)
                    .frame(width: 10, height: 10)
                    .modifier(PulsingDot())
                Text("Listening...")
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if !viewModel.speechService.currentTranscript.isEmpty {
                Button("Clear") {
                    viewModel.speechService.clearTranscript()
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private var transcriptSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Transcript")
                    .font(.headline)
                Spacer()
                if !viewModel.speechService.currentTranscript.isEmpty {
                    Button {
                        let text = viewModel.speechService.getFullTranscript()
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(text, forType: .string)
                    } label: {
                        Image(systemName: "doc.on.doc")
                    }
                    .buttonStyle(.borderless)

                    Button {
                        TextSimulatorService.shared.pasteText(viewModel.speechService.getFullTranscript())
                    } label: {
                        Image(systemName: "arrow.up.doc")
                    }
                    .buttonStyle(.borderless)
                }
            }

            let fullText = viewModel.speechService.getFullTranscript()
            if fullText.isEmpty {
                Text("Press Start Recording to begin dictation...")
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
                    .padding(12)
                    .background(Color(nsColor: .controlBackgroundColor))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                ScrollView {
                    Text(fullText)
                        .font(.body)
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                        .textSelection(.enabled)
                        .padding(12)
                }
                .frame(minHeight: 150)
                .background(Color(nsColor: .textBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color(nsColor: .separatorColor), lineWidth: 1)
                )
            }
        }
    }

    private var actions: some View {
        Group {
            if !viewModel.speechService.currentTranscript.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Process Transcript")
                        .font(.headline)

                    HStack(spacing: 12) {
                        Button {
                            let text = viewModel.speechService.getFullTranscript()
                            viewModel.inputText = text
                            Task { await viewModel.correctGrammar() }
                        } label: {
                            Label("Grammar Fix", systemImage: "checkmark.circle")
                        }
                        .buttonStyle(.bordered)

                        Button {
                            let text = viewModel.speechService.getFullTranscript()
                            viewModel.inputText = text
                            Task { await viewModel.translate() }
                        } label: {
                            Label("Translate", systemImage: "globe")
                        }
                        .buttonStyle(.bordered)

                        Button {
                            let text = viewModel.speechService.getFullTranscript()
                            viewModel.inputText = text
                            Task { await viewModel.improveWriting() }
                        } label: {
                            Label("Improve Writing", systemImage: "sparkles")
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }

            if let error = viewModel.speechService.errorMessage {
                HStack {
                    Image(systemName: "exclamationmark.triangle")
                        .foregroundStyle(.red)
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
        }
    }
}

private struct PulsingDot: ViewModifier {
    @State private var isPulsing = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPulsing ? 1.5 : 1.0)
            .opacity(isPulsing ? 0.5 : 1.0)
            .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: isPulsing)
            .onAppear { isPulsing = true }
    }
}
