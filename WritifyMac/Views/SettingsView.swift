import SwiftUI

struct SettingsView: View {
    @ObservedObject var settingsService = SettingsService.shared
    @State private var apiKey: String = ""
    @State private var selectedTone: GroqTone = .default
    @State private var selectedPrimaryLanguage: String = "en-US"
    @State private var selectedSecondaryLanguage: String = "ar-EG"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Settings")
                    .font(.title2)
                    .fontWeight(.bold)

                groqSection
                speechSection
                hotkeySection
                generalSection
                aboutSection
            }
            .padding(24)
        }
        .onAppear {
            apiKey = settingsService.settings.groqApiKey
            selectedPrimaryLanguage = settingsService.settings.primaryLanguage
            selectedSecondaryLanguage = settingsService.settings.secondaryLanguage
        }
    }

    private var groqSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Groq AI", systemImage: "brain")
                .font(.headline)

            SecureField("API Key", text: $apiKey)
                .textFieldStyle(.roundedBorder)
                .onChange(of: apiKey) { _, newValue in
                    settingsService.settings.groqApiKey = newValue
                    GroqService.shared.setApiKey(newValue)
                }

            if apiKey.isEmpty {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                    Text("API key required for AI features (grammar, translation, improvement)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } else {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                    Text("API key configured")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Default Tone")
                    .font(.subheadline)
                Picker("Default Tone", selection: $selectedTone) {
                    ForEach(GroqTone.allCases) { tone in
                        Text(tone.displayName).tag(tone)
                    }
                }
                .labelsHidden()
            }
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var speechSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Speech Recognition", systemImage: "mic")
                .font(.headline)

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Primary Language")
                        .font(.caption)
                    Picker("", selection: $selectedPrimaryLanguage) {
                        ForEach(SpeechLanguage.defaults) { lang in
                            Text(lang.displayName).tag(lang.code)
                        }
                    }
                    .labelsHidden()
                    .onChange(of: selectedPrimaryLanguage) { _, newValue in
                        settingsService.settings.primaryLanguage = newValue
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Secondary Language")
                        .font(.caption)
                    Picker("", selection: $selectedSecondaryLanguage) {
                        ForEach(SpeechLanguage.defaults) { lang in
                            Text(lang.displayName).tag(lang.code)
                        }
                    }
                    .labelsHidden()
                    .onChange(of: selectedSecondaryLanguage) { _, newValue in
                        settingsService.settings.secondaryLanguage = newValue
                    }
                }
            }

            Toggle("Dual Language Mode", isOn: Binding(
                get: { settingsService.settings.useDualLanguageMode },
                set: { settingsService.settings.useDualLanguageMode = $0 }
            ))

            HStack {
                Text("Silence Timeout")
                    .font(.caption)
                Slider(value: Binding(
                    get: { Double(settingsService.settings.silenceTimeoutSeconds) },
                    set: { settingsService.settings.silenceTimeoutSeconds = Int($0) }
                ), in: 5...120, step: 5)
                Text("\(settingsService.settings.silenceTimeoutSeconds)s")
                    .font(.caption)
                    .monospacedDigit()
            }
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var hotkeySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Hotkeys", systemImage: "keyboard")
                .font(.headline)

            hotkeyRow("Convert", config: settingsService.settings.convertHotkey)
            hotkeyRow("Grammar", config: settingsService.settings.grammarHotkey)
            hotkeyRow("Translate", config: settingsService.settings.translateHotkey)
            hotkeyRow("Improve", config: settingsService.settings.improveHotkey)
            hotkeyRow("Speech", config: settingsService.settings.speechHotkey)
            hotkeyRow("Direct Type", config: settingsService.settings.directTypeHotkey)

            Text("Note: Hotkeys work globally when Writify is running.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func hotkeyRow(_ label: String, config: HotkeyConfig) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(config.displayString)
                .fontWeight(.medium)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(nsColor: .windowBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 4))
        }
    }

    private var generalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("General", systemImage: "gear")
                .font(.headline)

            Toggle("Show menu bar icon", isOn: Binding(
                get: { settingsService.settings.showMenuBarIcon },
                set: { settingsService.settings.showMenuBarIcon = $0 }
            ))

            Toggle("Play sounds", isOn: Binding(
                get: { settingsService.settings.playSound },
                set: { settingsService.settings.playSound = $0 }
            ))

            Toggle("Show notifications", isOn: Binding(
                get: { settingsService.settings.showNotification },
                set: { settingsService.settings.showNotification = $0 }
            ))
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("About", systemImage: "info.circle")
                .font(.headline)

            HStack {
                Text("Writify for macOS")
                    .fontWeight(.medium)
                Text("v1.0.0")
                    .foregroundStyle(.secondary)
            }
            Text("Smart writing assistant — keyboard conversion, speech-to-text, and AI tools.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
