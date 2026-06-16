import Foundation
import Testing
@testable import GitHubAutocomplete

// MARK: - Test support

private enum TestError: Error { case boom }

private let baseURL = URL(string: "https://api.github.com")!

private func isUsersEndpoint(_ endpoint: any APIEndpoint) -> Bool {
  endpoint.url(relativeTo: baseURL).path.contains("users")
}

private func queryValue(_ endpoint: any APIEndpoint) -> String {
  let url = endpoint.url(relativeTo: baseURL)
  return URLComponents(url: url, resolvingAgainstBaseURL: false)?
    .queryItems?.first { $0.name == "q" }?.value ?? ""
}

/// Closure-driven `APIClient` stub: returns raw JSON (or throws) per endpoint,
/// so each test fully controls the two GitHub responses.
private struct StubAPIClient: APIClient {
  let handler: @Sendable (any APIEndpoint) async throws -> Data

  func fetch<T>(_ endpoint: any APIEndpoint, as type: T.Type) async throws -> T
  where T: Decodable, T: Sendable {
    let data = try await handler(endpoint)
    return try JSONDecoder().decode(T.self, from: data)
  }
}

private func usersJSON(_ logins: [String]) -> Data {
  let items = logins
    .map { #"{"login":"\#($0)","html_url":"https://github.com/\#($0)"}"# }
    .joined(separator: ",")
  return Data(#"{"items":[\#(items)]}"#.utf8)
}

private func reposJSON(_ repos: [(name: String, fullName: String)]) -> Data {
  let items = repos
    .map { #"{"name":"\#($0.name)","full_name":"\#($0.fullName)","html_url":"https://github.com/\#($0.fullName)"}"# }
    .joined(separator: ",")
  return Data(#"{"items":[\#(items)]}"#.utf8)
}

private func fastConfig(minimum: Int = 3) -> AutocompleteConfiguration {
  AutocompleteConfiguration(minimumCharacters: minimum, debounceMilliseconds: 10)
}

// MARK: - Service: combine / sort / limit

@Test func combinesAndSortsUsersAndRepositoriesAlphabetically() async throws {
  let client = StubAPIClient { endpoint in
    isUsersEndpoint(endpoint)
      ? usersJSON(["zebra", "apple"])
      : reposJSON([("vscode", "microsoft/vscode"), ("swift", "apple/swift")])
  }

  let results = try await GitHubService(client: client).search(query: "swift", limit: 3)

  // Sorted by login / repo-name: apple, swift(→apple/swift), vscode(→microsoft/vscode)
  #expect(results.count == 3)
  #expect(results.map(\.displayText) == ["apple", "apple/swift", "microsoft/vscode"])
}

@Test func limitsCombinedResultsToRequestedMaximum() async throws {
  let logins = (0..<40).map { String(format: "user%03d", $0) }
  let repos = (0..<40).map {
    (name: String(format: "repo%03d", $0), fullName: "org/" + String(format: "repo%03d", $0))
  }
  let client = StubAPIClient { endpoint in
    isUsersEndpoint(endpoint) ? usersJSON(logins) : reposJSON(repos)
  }

  let results = try await GitHubService(client: client).search(query: "user", limit: 50)

  #expect(results.count == 50)
}

// MARK: - Service: error handling

@Test func returnsPartialResultsWhenOneRequestFails() async throws {
  let client = StubAPIClient { endpoint in
    if isUsersEndpoint(endpoint) { return usersJSON(["alpha", "omega"]) }
    throw TestError.boom
  }

  let results = try await GitHubService(client: client).search(query: "swift", limit: 50)

  #expect(results.map(\.displayText) == ["alpha", "omega"])
}

@Test func throwsWhenBothRequestsFail() async {
  let client = StubAPIClient { _ in throw TestError.boom }

  do {
    _ = try await GitHubService(client: client).search(query: "swift", limit: 50)
    Issue.record("Expected search to throw when both requests fail")
  } catch {
    // Expected.
  }
}

// MARK: - ViewModel: states & input handling

@Test @MainActor func viewModelIgnoresQueriesBelowMinimum() async {
  let client = StubAPIClient { endpoint in
    isUsersEndpoint(endpoint) ? usersJSON([]) : reposJSON([])
  }
  let viewModel = AutocompleteViewModel(
    service: GitHubService(client: client),
    configuration: fastConfig()
  )

  viewModel.queryChanged("sw")
  #expect(viewModel.state == .idle)

  viewModel.queryChanged("swi")
  try? await Task.sleep(for: .milliseconds(60))
  #expect(viewModel.state == .empty)
}

@Test @MainActor func viewModelShowsErrorWhenSearchFails() async {
  let client = StubAPIClient { _ in throw TestError.boom }
  let viewModel = AutocompleteViewModel(
    service: GitHubService(client: client),
    configuration: fastConfig()
  )

  viewModel.queryChanged("swift")
  try? await Task.sleep(for: .milliseconds(80))

  guard case .error = viewModel.state else {
    Issue.record("Expected error state, got \(viewModel.state)")
    return
  }
}

@Test @MainActor func selectionSuppressesFollowUpSearch() async {
  let client = StubAPIClient { endpoint in
    isUsersEndpoint(endpoint) ? usersJSON([]) : reposJSON([])
  }
  let viewModel = AutocompleteViewModel(
    service: GitHubService(client: client),
    configuration: fastConfig()
  )

  viewModel.select(
    .user(login: "apple", htmlURL: URL(string: "https://github.com/apple")!),
    updateText: { _ in },
    onSelect: { _ in }
  )

  // The text write that selection triggers must not re-open the results list.
  viewModel.queryChanged("apple")
  #expect(viewModel.state == .idle)
}

@Test @MainActor func laterQuerySupersedesInFlightSearch() async {
  // Each response echoes its query as a user login, after a network delay.
  let client = StubAPIClient { endpoint in
    let query = queryValue(endpoint)
    try await Task.sleep(for: .milliseconds(60))
    return isUsersEndpoint(endpoint) ? usersJSON([query]) : reposJSON([])
  }
  let viewModel = AutocompleteViewModel(
    service: GitHubService(client: client),
    configuration: fastConfig()
  )

  viewModel.queryChanged("aaa")
  try? await Task.sleep(for: .milliseconds(30)) // let "aaa" reach the in-flight network
  viewModel.queryChanged("bbb")
  try? await Task.sleep(for: .milliseconds(250))

  guard case let .loaded(results) = viewModel.state else {
    Issue.record("Expected loaded state, got \(viewModel.state)")
    return
  }
  #expect(results.map(\.displayText) == ["bbb"])
}
