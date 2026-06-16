import Foundation
import Observation

public enum AutocompleteState: Equatable, Sendable {
  case idle
  case loading
  case loaded([GitHubSearchResult])
  case empty
  case error(String)
}

@Observable
@MainActor
public final class AutocompleteViewModel {
  public private(set) var state: AutocompleteState = .idle

  private let service: GitHubService
  private let configuration: AutocompleteConfiguration
  private var debounceTask: Task<Void, Never>?
  private var searchTask: Task<Void, Never>?
  private var suppressNextSearch = false

  public init(
    service: GitHubService = GitHubService(),
    configuration: AutocompleteConfiguration = AutocompleteConfiguration()
  ) {
    self.service = service
    self.configuration = configuration
  }

  public func queryChanged(_ query: String) {
    debounceTask?.cancel()
    searchTask?.cancel()

    if suppressNextSearch {
      suppressNextSearch = false
      state = .idle
      return
    }

    guard query.count >= configuration.minimumCharacters else {
      state = .idle
      return
    }

    state = .loading

    debounceTask = Task {
      try? await Task.sleep(for: .milliseconds(configuration.debounceMilliseconds))
      guard !Task.isCancelled else { return }

      searchTask = Task {
        do {
          let results = try await service.search(
            query: query,
            limit: configuration.resultLimit,
            minimumCharacters: configuration.minimumCharacters
          )
          guard !Task.isCancelled else { return }
          state = results.isEmpty ? .empty : .loaded(results)
        } catch is CancellationError {
          return
        } catch {
          guard !Task.isCancelled else { return }
          state = .error(error.localizedDescription)
        }
      }

      await searchTask?.value
    }
  }

  public func select(
    _ result: GitHubSearchResult,
    updateText: (String) -> Void,
    onSelect: (GitHubSearchResult) -> Void
  ) {
    debounceTask?.cancel()
    searchTask?.cancel()
    suppressNextSearch = true
    updateText(result.displayText)
    onSelect(result)
    state = .idle
  }

  public var isOverlayVisible: Bool {
    switch state {
    case .idle:
      false
    case .loading, .loaded, .empty, .error:
      true
    }
  }
}
