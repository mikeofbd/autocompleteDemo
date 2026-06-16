# AutocompleteDemo

A GitHub users and repositories autocomplete for iOS.

The reusable component lives in a local Swift package, `GitHubAutocomplete`. The `AutocompleteDemo` app is a small demo that uses it.

Open `AutocompleteDemo.xcworkspace` in Xcode 26.2 (iOS 26 SDK).

## The package

`GitHubAutocomplete` contains everything: the networking layer, the GitHub search service, the search view model (debounce, cancellation, loading/empty/error states), and the SwiftUI overlay and text field modifier. The app target only shows a simple demo screen with a text field.

## Usage

Attach the modifier to any text field, and add the overlay to the surrounding/root view:

```swift
import GitHubAutocomplete

TextField("GitHub user or repository", text: $query)
  .githubAutocomplete(text: $query) { result in
    // result is the selected user or repository
  }

// on the container view:
.githubAutocompleteOverlay()
```

Searching starts at 3 characters, fetches users and repositories together, merges them into one alphabetically sorted list (max 50), and shows it in an overlay below the field. Tapping a result fills the field and calls `onSelect`. Minimum length, debounce, result limit, and overlay height are configurable.

## Tests

Run the `AutocompleteDemo` scheme (⌘U) to run the app and package tests together, or run `swift test` inside `GitHubAutocomplete`.
