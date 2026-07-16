import SwiftUI

/// Renders the four canonical screen states consistently across every feature.
struct ViewStateContainer<Data, Content: View>: View {
    let state: ViewState<Data>
    var emptyTitle: String = "Nothing here yet"
    var emptyMessage: String = ""
    var retry: (() -> Void)? = nil
    @ViewBuilder var content: (Data) -> Content

    var body: some View {
        switch state {
        case .idle, .loading:
            ProgressView().controlSize(.large).frame(maxWidth: .infinity, minHeight: 200)
        case .loaded(let data):
            content(data)
        case .empty:
            ContentUnavailableView(emptyTitle, systemImage: "sparkles", description: Text(emptyMessage))
        case .error(let message):
            ContentUnavailableView {
                Label("Something went wrong", systemImage: "exclamationmark.triangle")
            } description: {
                Text(message)
            } actions: {
                if let retry { Button("Try again", action: retry).buttonStyle(.borderedProminent) }
            }
        }
    }
}
