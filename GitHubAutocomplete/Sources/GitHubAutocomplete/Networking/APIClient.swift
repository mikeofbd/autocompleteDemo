import Foundation

public protocol APIClient: Sendable {
  func fetch<T: Decodable & Sendable>(_ endpoint: any APIEndpoint, as type: T.Type) async throws -> T
}

public struct URLSessionAPIClient: APIClient {
  private let baseURL: URL
  private let session: URLSession
  private let decoder: JSONDecoder
  private let interceptors: [any RequestInterceptor]

  public init(
    baseURL: URL,
    session: URLSession = .shared,
    decoder: JSONDecoder = JSONDecoder(),
    interceptors: [any RequestInterceptor] = []
  ) {
    self.baseURL = baseURL
    self.session = session
    self.decoder = decoder
    self.interceptors = interceptors
  }

  public func fetch<T: Decodable & Sendable>(_ endpoint: any APIEndpoint, as type: T.Type) async throws -> T {
    let url = endpoint.url(relativeTo: baseURL)
    var request = URLRequest(url: url)
    request.httpMethod = "GET"
    request.setValue("application/json", forHTTPHeaderField: "Accept")

    for interceptor in interceptors {
      interceptor.adapt(&request)
    }

    let (data, response) = try await session.data(for: request)

    guard let httpResponse = response as? HTTPURLResponse else {
      throw APIError.invalidResponse
    }

    guard (200...299).contains(httpResponse.statusCode) else {
      throw APIError.httpStatus(httpResponse.statusCode)
    }

    return try decoder.decode(T.self, from: data)
  }
}
