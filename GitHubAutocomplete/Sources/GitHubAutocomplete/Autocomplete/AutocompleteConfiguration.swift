import CoreGraphics
import Foundation

public struct AutocompleteConfiguration: Sendable {
  public var minimumCharacters: Int
  public var debounceMilliseconds: Int
  public var resultLimit: Int
  public var maxOverlayHeight: CGFloat

  public init(
    minimumCharacters: Int = 3,
    debounceMilliseconds: Int = 300,
    resultLimit: Int = 50,
    maxOverlayHeight: CGFloat = 280
  ) {
    self.minimumCharacters = minimumCharacters
    self.debounceMilliseconds = debounceMilliseconds
    self.resultLimit = resultLimit
    self.maxOverlayHeight = maxOverlayHeight
  }
}
