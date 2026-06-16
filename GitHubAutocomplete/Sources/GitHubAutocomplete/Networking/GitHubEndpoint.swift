import Foundation

public enum GitHubEndpoint: APIEndpoint, Equatable, Sendable {
  case searchUsers(query: String, perPage: Int)
  case searchRepositories(query: String, perPage: Int)

  public func url(relativeTo baseURL: URL) -> URL {
    let path: String
    switch self {
    case .searchUsers:
      path = "search/users"
    case .searchRepositories:
      path = "search/repositories"
    }

    var components = URLComponents(
      url: baseURL.appending(path: path),
      resolvingAgainstBaseURL: false
    )!

    switch self {
    case .searchUsers(let query, let perPage),
         .searchRepositories(let query, let perPage):
      components.queryItems = [
        URLQueryItem(name: "q", value: query),
        URLQueryItem(name: "per_page", value: String(perPage)),
      ]
    }

    guard let url = components.url else {
      preconditionFailure("Failed to build GitHub endpoint URL.")
    }

    return url
  }
}
