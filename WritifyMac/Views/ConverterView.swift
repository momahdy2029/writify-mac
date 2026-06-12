import SwiftUI

struct ConverterView: View {
    @ObservedObject var viewModel: MainViewModel
    @State private var direction: ConversionDirection = .auto

    private enum ConversionDirection: String, CaseIterable {
        case auto = "Auto Detect"
        case enToAr = "English → Arabic"
        case arToEn = "Arabic → English"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Keyboard Converter")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Convert text between Arabic and English keyboard layouts.")
                    .foregroundStyle(.secondary)

                directionPicker

                inputSection

                actionButtons

                if !viewModel.outputText.isEmpty {
                    outputSection
                }

                mappingsReference
            }
            .padding(24)
        }
    }

    private var directionPicker: some View {
        Picker("Direction", selection: $direction) {
            ForEach(ConversionDirection.allCases, id: \.self) { dir in
                Text(dir.rawValue).tag(dir)
            }
        }
        .pickerStyle(.segmented)
    }

    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Input Text")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            TextEditor(text: $viewModel.inputText)
                .font(.body)
                .frame(minHeight: 100)
                .padding(8)
                .background(Color(nsColor: .controlBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color(nsColor: .separatorColor), lineWidth: 1)
                )
        }
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button("Convert") {
                convert()
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.inputText.isEmpty)

            Button("Convert & Type") {
                convert()
                viewModel.convertAndType()
            }
            .buttonStyle(.bordered)
            .disabled(viewModel.inputText.isEmpty)

            Button("Convert Clipboard") {
                viewModel.convertClipboard()
            }
            .buttonStyle(.bordered)

            if !viewModel.outputText.isEmpty {
                Spacer()
                Button("Copy") { viewModel.copyOutput() }
                    .buttonStyle(.bordered)
                Button("Paste to App") { viewModel.pasteOutput() }
                    .buttonStyle(.bordered)
            }
        }
    }

    private var outputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Result")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            TextEditor(text: .constant(viewModel.outputText))
                .font(.body)
                .frame(minHeight: 100)
                .padding(8)
                .background(Color(nsColor: .textBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color(nsColor: .separatorColor), lineWidth: 1)
                )
        }
    }

    private var mappingsReference: some View {
        VStack(alignment: .leading, spacing: 8) {
            DisclosureGroup("Keyboard Mappings Reference") {
                mappingsGrid
            }
            .font(.subheadline)
        }
    }

    private var mappingsGrid: some View {
        let rows: [[String]] = [
            ["q → ض", "w → ص", "e → ث", "r → ق", "t → ف"],
            ["y → غ", "u → ع", "i → ه", "o → خ", "p → ح"],
            ["a → ش", "s → س", "d → ي", "f → ب", "g → ل"],
            ["h → ا", "j → ت", "k → ن", "l → م", "; → ك"],
            ["z → ئ", "x → ء", "c → ؤ", "v → ر", "b → لا"],
            ["n → ى", "m → ة", ", → و", ". → ز", "/ → ظ"],
        ]

        return VStack(alignment: .leading, spacing: 4) {
            ForEach(rows, id: \.first) { row in
                HStack(spacing: 16) {
                    ForEach(row, id: \.self) { mapping in
                        Text(mapping)
                            .font(.caption)
                            .monospaced()
                            .frame(minWidth: 80, alignment: .leading)
                    }
                }
            }
        }
        .padding(8)
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private func convert() {
        guard !viewModel.inputText.isEmpty else { return }
        let converter = TextConverterService.shared
        switch direction {
        case .auto:
            viewModel.outputText = converter.convert(viewModel.inputText)
        case .enToAr:
            viewModel.outputText = converter.englishToArabicConvert(viewModel.inputText)
        case .arToEn:
            viewModel.outputText = converter.arabicToEnglishConvert(viewModel.inputText)
        }
    }
}
