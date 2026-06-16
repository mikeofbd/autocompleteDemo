import SwiftUI

struct AutocompleteResultsOverlay: View {
  let state: AutocompleteState
  let maxHeight: CGFloat
  let onSelect: (GitHubSearchResult) -> Void

  var body: some View {
    Group {
      switch state {
      case .idle:
        EmptyView()

      case .loading:
        HStack(spacing: 8) {
          ProgressView()
          Text("Searching…")
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)

      case .empty:
        Text("No results")
          .foregroundStyle(.secondary)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(.horizontal, 12)
          .padding(.vertical, 10)

      case .error(let message):
        Text(message)
          .foregroundStyle(.red)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(.horizontal, 12)
          .padding(.vertical, 10)

      case .loaded(let results):
        ScrollView {
          LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(results) { result in
              Button {
                onSelect(result)
              } label: {
                VStack(alignment: .leading, spacing: 2) {
                  Text(result.displayText)
                    .foregroundStyle(.primary)
                  Text(result.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
              }
              .buttonStyle(.plain)

              if result.id != results.last?.id {
                Divider()
              }
            }
          }
        }
        .frame(maxHeight: maxHeight)
      }
    }
    .background(.regularMaterial)
    .clipShape(RoundedRectangle(cornerRadius: 10))
    .overlay {
      RoundedRectangle(cornerRadius: 10)
        .strokeBorder(.quaternary)
    }
    .shadow(radius: 4, y: 2)
  }
}
