import GitHubAutocomplete
import SwiftUI

struct AutocompleteDemoView: View {
  @State private var viewModel = AutocompleteDemoViewModel()

  var body: some View {
    List {
      Section("Search") {
        TextField("GitHub user or repository", text: $viewModel.query)
          .textInputAutocapitalization(.never)
          .autocorrectionDisabled()
          .githubAutocomplete(text: $viewModel.query) { result in
            viewModel.selectedResult = result
          }
      }

      if let selectedResult = viewModel.selectedResult {
        Section("Selected") {
          Text(selectedResult.displayText)
          Text(selectedResult.subtitle)
            .font(.caption)
            .foregroundStyle(.secondary)
        }
      }
    }
    .githubAutocompleteOverlay()
    .navigationTitle("Autocomplete Demo")
  }
}

#Preview {
  NavigationStack {
    AutocompleteDemoView()
  }
}
