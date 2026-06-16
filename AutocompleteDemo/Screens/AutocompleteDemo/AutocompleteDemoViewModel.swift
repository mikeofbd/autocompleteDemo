import Foundation
import GitHubAutocomplete
import Observation

@Observable
@MainActor
final class AutocompleteDemoViewModel {
  var query = ""
  var selectedResult: GitHubSearchResult?
}
