import Foundation

/// Mutates an outgoing request before it is sent — e.g. to attach headers.
public protocol RequestInterceptor: Sendable {
  func adapt(_ request: inout URLRequest)
}

/// Adds a fixed set of HTTP headers to every request.
public struct HeaderInterceptor: RequestInterceptor {
  public let headers: [String: String]

  public init(headers: [String: String]) {
    self.headers = headers
  }

  public func adapt(_ request: inout URLRequest) {
    for (field, value) in headers {
      request.setValue(value, forHTTPHeaderField: field)
    }
  }
}
