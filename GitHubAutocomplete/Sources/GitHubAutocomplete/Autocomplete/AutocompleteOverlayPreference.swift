import SwiftUI

struct AutocompleteOverlayPreference: PreferenceKey {
  struct Value: Equatable {
    var fieldFrame: CGRect = .zero
    var isVisible: Bool = false
    var state: AutocompleteState = .idle
    var handleID: UUID?

    static func == (lhs: Self, rhs: Self) -> Bool {
      lhs.fieldFrame == rhs.fieldFrame
        && lhs.isVisible == rhs.isVisible
        && lhs.state == rhs.state
        && lhs.handleID == rhs.handleID
    }
  }

  static let defaultValue = Value()

  static func reduce(value: inout Value, nextValue: () -> Value) {
    let next = nextValue()
    if next.handleID != nil {
      value = next
    }
  }
}

@MainActor
final class AutocompleteFieldHandle: Identifiable {
  let id = UUID()
  let viewModel: AutocompleteViewModel
  private let updateText: (String) -> Void
  private let onSelect: (GitHubSearchResult) -> Void

  init(
    viewModel: AutocompleteViewModel,
    updateText: @escaping (String) -> Void,
    onSelect: @escaping (GitHubSearchResult) -> Void
  ) {
    self.viewModel = viewModel
    self.updateText = updateText
    self.onSelect = onSelect
  }

  func select(_ result: GitHubSearchResult) {
    viewModel.select(result, updateText: updateText, onSelect: onSelect)
  }
}

@MainActor
enum AutocompleteOverlayRegistry {
  static var handles: [UUID: AutocompleteFieldHandle] = [:]
}
