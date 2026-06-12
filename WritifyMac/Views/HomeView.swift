import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: MainViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                quickActions
                inputOutputSection
            }
            .padding(24)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Welcome to Writify")
                .font(.title)
                .fontWeight(.bold)
            Text("Smart writing assistant — keyboard conversion, AI text processing, and speech-to-text.")
                .foregroundStyle(.secondary)
        }
    }

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.headline)

            HStack(spacing: 12) {
                actionCard("Convert Clipboard", icon: "arrow.left.arrow.right", color: .blue) {
                    viewModel.convertClipboard()
                }
                actionCard("Grammar Fix", icon: "checkmark.circle", color: .green) {
                    Task { await viewModel.processClipboardGrammar() }
                }
                actionCard("Translate", icon: "globe", color: .orange) {
                    Task { await viewModel.processClipboardTranslate() }
                }
            }
        }
    }

    private var inputOutputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Text Tools")
                .font(.headline)

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Input")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    TextEditor(text: $viewModel.inputText)
                        .font(.body)
                        .frame(minHeight: 120)
                        .padding(8)
                        .background(Color(nsColor: .controlBackgroundColor))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color(nsColor: .separatorColor), lineWidth: 1)
                        )
                }

                VStack(spacing: 8) {
                    Button { viewModel.convertText() } label: {
                        Image(systemName: "arrow.right")
                    }
                    .buttonStyle(.bordered)
                    .disabled(viewModel.inputText.isEmpty)

                    Button { Task { await viewModel.correctGrammar() } } label: {
                        Image(systemName: "textformat.abc")
                    }
                    .buttonStyle(.bordered)
                    .disabled(viewModel.inputText.isEmpty || viewModel.isProcessing)

                    Button { Task { await viewModel.translate() } } label: {
                        Image(systemName: "globe")
                    }
                    .buttonStyle(.bordered)
                    .disabled(viewModel.inputText.isEmpty || viewModel.isProcessing)

                    Button { Task { await viewModel.improveWriting() } } label: {
                        Image(systemName: "sparkles")
                    }
                    .buttonStyle(.bordered)
                    .disabled(viewModel.inputText.isEmpty || viewModel.isProcessing)
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Output")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Button { viewModel.copyOutput() } label: {
                            Image(systemName: "doc.on.doc")
                        }
                        .buttonStyle(.borderless)
                        .disabled(viewModel.outputText.isEmpty)

                        Button { viewModel.pasteOutput() } label: {
                            Image(systemName: "arrow.up.doc")
                        }
                        .buttonStyle(.borderless)
                        .disabled(viewModel.outputText.isEmpty)
                    }

                    TextEditor(text: .constant(viewModel.outputText))
                        .font(.body)
                        .frame(minHeight: 120)
                        .padding(8)
                        .background(Color(nsColor: .controlBackgroundColor))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color(nsColor: .separatorColor), lineWidth: 1)
                        )
                }
            }

            if viewModel.isProcessing {
                HStack {
                    ProgressView()
                        .controlSize(.small)
                    Text(viewModel.statusMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private func actionCard(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(color)
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(nsColor: .separatorColor), lineWidth: 0.5)
            )
        }
        .buttonStyle(.plain)
    }
}
