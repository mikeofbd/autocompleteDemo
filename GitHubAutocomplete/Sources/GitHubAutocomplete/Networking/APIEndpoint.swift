import Foundation

public protocol APIEndpoint: Sendable {
  func url(relativeTo baseURL: URL) -> URL
}
