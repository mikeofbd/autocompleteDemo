import XCTest
@testable import AutocompleteDemo

final class AutocompleteDemoTests: XCTestCase {
  @MainActor
  func testAutocompleteDemoViewModelStartsWithoutSelection() {
    let viewModel = AutocompleteDemoViewModel()

    XCTAssertTrue(viewModel.query.isEmpty)
    XCTAssertNil(viewModel.selectedResult)
  }
}
