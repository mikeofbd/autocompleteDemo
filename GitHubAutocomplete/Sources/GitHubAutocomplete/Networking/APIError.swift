import Foundation

public enum APIError: LocalizedError, Sendable {
  case invalidURL
  case invalidResponse
  case httpStatus(Int)

  public var errorDescription: String? {
    switch self {
    case .invalidURL:
      "The request URL could not be built."
    case .invalidResponse:
      "The server returned an unexpected response."
    case .httpStatus(let code):
      "The server returned HTTP \(code)."
    }
  }
}
