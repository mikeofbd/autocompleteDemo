import SwiftUI

public extension View {
  /// Attach to the text field. Pair with `githubAutocompleteOverlay()` on a root container.
  func githubAutocomplete(
    text: Binding<String>,
    configuration: AutocompleteConfiguration = AutocompleteConfiguration(),
    service: GitHubService = GitHubService(),
    onSelect: @escaping (GitHubSearchResult) -> Void = { _ in }
  ) -> some View {
    modifier(
      GitHubAutocompleteFieldModifier(
        text: text,
        configuration: configuration,
        service: service,
        onSelect: onSelect
      )
    )
  }

  /// Attach to the root view that contains the autocomplete text field (e.g. `List`, `NavigationStack`).
  func githubAutocompleteOverlay(
    configuration: AutocompleteConfiguration = AutocompleteConfiguration()
  ) -> some View {
    modifier(GitHubAutocompleteOverlayModifier(configuration: configuration))
  }
}

private struct GitHubAutocompleteFieldModifier: ViewModifier {
  @Binding var text: String
  let configuration: AutocompleteConfiguration
  let service: GitHubService
  let onSelect: (GitHubSearchResult) -> Void

  @State private var viewModel: AutocompleteViewModel
  @State private var handle: AutocompleteFieldHandle

  init(
    text: Binding<String>,
    configuration: AutocompleteConfiguration,
    service: GitHubService,
    onSelect: @escaping (GitHubSearchResult) -> Void
  ) {
    _text = text
    self.configuration = configuration
    self.service = service
    self.onSelect = onSelect

    let viewModel = AutocompleteViewModel(service: service, configuration: configuration)
    _viewModel = State(initialValue: viewModel)
    _handle = State(
      initialValue: AutocompleteFieldHandle(
        viewModel: viewModel,
        updateText: { text.wrappedValue = $0 },
        onSelect: onSelect
      )
    )
  }

  func body(content: Content) -> some View {
    content
      .background {
        GeometryReader { geometry in
          Color.clear
            .preference(
              key: AutocompleteOverlayPreference.self,
              value: AutocompleteOverlayPreference.Value(
                fieldFrame: geometry.frame(in: .global),
                isVisible: viewModel.isOverlayVisible,
                state: viewModel.state,
                handleID: handle.id
              )
            )
        }
      }
      .onAppear {
        AutocompleteOverlayRegistry.handles[handle.id] = handle
        if text.count >= configuration.minimumCharacters {
          viewModel.queryChanged(text)
        }
      }
      .onDisappear {
        AutocompleteOverlayRegistry.handles.removeValue(forKey: handle.id)
      }
      .onChange(of: text) { _, newValue in
        viewModel.queryChanged(newValue)
      }
  }
}

private struct GitHubAutocompleteOverlayModifier: ViewModifier {
  let configuration: AutocompleteConfiguration

  @State private var presentation = AutocompleteOverlayPreference.defaultValue

  func body(content: Content) -> some View {
    content
      .onPreferenceChange(AutocompleteOverlayPreference.self) { presentation = $0 }
      .overlay {
        if presentation.isVisible,
           let handleID = presentation.handleID,
           let handle = AutocompleteOverlayRegistry.handles[handleID] {
          GeometryReader { rootGeometry in
            let rootFrame = rootGeometry.frame(in: .global)
            let fieldBottom = presentation.fieldFrame.maxY - rootFrame.minY

            AutocompleteResultsOverlay(
              state: presentation.state,
              maxHeight: configuration.maxOverlayHeight
            ) { result in
              handle.select(result)
            }
            .frame(width: rootGeometry.size.width)
            .offset(y: fieldBottom + 4)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
          }
          .ignoresSafeArea(.container, edges: [])
        }
      }
  }
}
