import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: MainViewModel

    var body: some View {
        HStack(spacing: 0) {
            SidebarView(selectedView: $viewModel.selectedView)

            Divider()

            mainContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK") { }
        } message: {
            Text(viewModel.errorMessage)
        }
    }

    @ViewBuilder
    private var mainContent: some View {
        switch viewModel.selectedView {
        case .home:
            HomeView(viewModel: viewModel)
        case .converter:
            ConverterView(viewModel: viewModel)
        case .speech:
            SpeechView(viewModel: viewModel)
        case .settings:
            SettingsView()
        }
    }
}
