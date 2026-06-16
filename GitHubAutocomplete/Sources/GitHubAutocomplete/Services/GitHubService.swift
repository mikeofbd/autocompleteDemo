import Foundation

public struct GitHubService: Sendable {
  private let client: any APIClient

  public init(
    client: any APIClient = URLSessionAPIClient(
      baseURL: URL(string: "https://api.github.com")!,
      interceptors: [
        HeaderInterceptor(headers: [
          "Accept": "application/vnd.github+json",
          "User-Agent": "GitHubAutocomplete",
        ]),
      ]
    )
  ) {
    self.client = client
  }

  /// Searches users and repositories concurrently, merges and sorts them.
  ///
  /// - Returns partial results if exactly one of the two requests fails.
  /// - Throws only when *both* requests fail (nothing to show).
  public func search(
    query: String,
    limit: Int = 50,
    minimumCharacters: Int = 1
  ) async throws -> [GitHubSearchResult] {
    let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
    guard trimmed.count >= minimumCharacters else { return [] }

    async let usersResults = users(matching: trimmed, limit: limit)
    async let repositoriesResults = repositories(matching: trimmed, limit: limit)

    var combined: [GitHubSearchResult] = []
    var succeededCount = 0
    var firstError: Error?

    do {
      combined += try await usersResults
      succeededCount += 1
    } catch {
      firstError = error
    }

    do {
      combined += try await repositoriesResults
      succeededCount += 1
    } catch {
      firstError = firstError ?? error
    }

    if succeededCount == 0, let firstError {
      throw firstError
    }

    return combined
      .sorted { $0.sortKey < $1.sortKey }
      .prefix(limit)
      .map(\.self)
  }

  private func users(matching query: String, limit: Int) async throws -> [GitHubSearchResult] {
    let response = try await client.fetch(
      GitHubEndpoint.searchUsers(query: query, perPage: limit),
      as: GitHubUserSearchResponse.self
    )
    return response.items.map { .user(login: $0.login, htmlURL: $0.htmlURL) }
  }

  private func repositories(matching query: String, limit: Int) async throws -> [GitHubSearchResult] {
    let response = try await client.fetch(
      GitHubEndpoint.searchRepositories(query: query, perPage: limit),
      as: GitHubRepositorySearchResponse.self
    )
    return response.items.map {
      .repository(name: $0.name, fullName: $0.fullName, htmlURL: $0.htmlURL)
    }
  }
}
