import Foundation

struct GitHubUserSearchResponse: Decodable, Sendable {
  let items: [GitHubUser]
}

struct GitHubUser: Decodable, Sendable {
  let login: String
  let htmlURL: URL

  enum CodingKeys: String, CodingKey {
    case login
    case htmlURL = "html_url"
  }
}

struct GitHubRepositorySearchResponse: Decodable, Sendable {
  let items: [GitHubRepository]
}

struct GitHubRepository: Decodable, Sendable {
  let name: String
  let fullName: String
  let htmlURL: URL

  enum CodingKeys: String, CodingKey {
    case name
    case fullName = "full_name"
    case htmlURL = "html_url"
  }
}

public enum GitHubSearchResult: Identifiable, Sendable, Equatable {
  case user(login: String, htmlURL: URL)
  case repository(name: String, fullName: String, htmlURL: URL)

  public var id: String {
    switch self {
    case .user(let login, _):
      "user:\(login)"
    case .repository(_, let fullName, _):
      "repo:\(fullName)"
    }
  }

  var sortKey: String {
    switch self {
    case .user(let login, _):
      login.lowercased()
    case .repository(let name, _, _):
      name.lowercased()
    }
  }

  public var displayText: String {
    switch self {
    case .user(let login, _):
      login
    case .repository(_, let fullName, _):
      fullName
    }
  }

  public var subtitle: String {
    switch self {
    case .user:
      "User"
    case .repository(_, let fullName, _):
      fullName
    }
  }
}
