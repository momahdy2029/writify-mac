import SwiftUI

struct SidebarView: View {
    @Binding var selectedView: AppView

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.accentColor)
                    .frame(width: 12, height: 12)
                Text("Writify")
                    .font(.headline)
                Text("v1.0")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.top, 20)
            .padding(.bottom, 16)

            ForEach(AppView.allCases, id: \.self) { view in
                sidebarButton(for: view)
            }

            Spacer()

            VStack(alignment: .leading, spacing: 4) {
                Text("Hotkeys")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 16)

                hotkeyRow("Convert", key: SettingsService.shared.settings.convertHotkey.displayString)
                hotkeyRow("Grammar", key: SettingsService.shared.settings.grammarHotkey.displayString)
                hotkeyRow("Translate", key: SettingsService.shared.settings.translateHotkey.displayString)
                hotkeyRow("Improve", key: SettingsService.shared.settings.improveHotkey.displayString)
                hotkeyRow("Speech", key: SettingsService.shared.settings.speechHotkey.displayString)
            }
            .padding(.bottom, 16)
        }
        .frame(minWidth: 200, maxWidth: 220)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private func sidebarButton(for view: AppView) -> some View {
        Button {
            selectedView = view
        } label: {
            HStack(spacing: 10) {
                Image(systemName: iconFor(view))
                    .frame(width: 20)
                Text(view.rawValue)
                    .font(.body)
            }
            .foregroundStyle(selectedView == view ? .primary : .secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(selectedView == view ? Color.accentColor.opacity(0.15) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 8)
    }

    private func hotkeyRow(_ label: String, key: String) -> some View {
        HStack {
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Spacer()
            Text(key)
                .font(.caption2)
                .fontWeight(.medium)
                .padding(.horizontal, 4)
                .padding(.vertical, 2)
                .background(Color(nsColor: .controlBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 4))
        }
        .padding(.horizontal, 16)
    }

    private func iconFor(_ view: AppView) -> String {
        switch view {
        case .home: return "house.fill"
        case .converter: return "keyboard"
        case .speech: return "mic.fill"
        case .settings: return "gearshape.fill"
        }
    }
}
