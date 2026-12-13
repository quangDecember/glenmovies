import RSS_Shared_Backend
import SwiftUI

/// The library: every show, a tap away from its episodes. Add a show by pasting its feed URL, swipe to remove one.
public struct MediaShowsView: View {
    let library: MediaLibrary
    let openUpNext: () -> Void

    @State private var isAddingShow = false
    @State private var feedText = ""
    @State private var addError: String?

    /// The shows in `library`; the Up Next button calls `openUpNext`.
    public init(library: MediaLibrary, openUpNext: @escaping () -> Void) {
        self.library = library
        self.openUpNext = openUpNext
    }

    public var body: some View {
        List {
            ForEach(library.shows) { show in
                NavigationLink(value: show.feedURL) {
                    MediaShowRow(show: show)
                }
                .accessibilityIdentifier("mediaCenter.show")
            }
            .onDelete { library.removeShows(atOffsets: $0) }
        }
        .navigationTitle(L10n.libraryTitle)
        .refreshable { await library.refresh() }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(L10n.upNext, systemImage: "list.bullet", action: openUpNext)
                    .accessibilityIdentifier("mediaCenter.openUpNext")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(L10n.addShow, systemImage: "plus") { isAddingShow = true }
                    .accessibilityIdentifier("mediaCenter.addShow")
            }
        }
        .alert(L10n.addShow, isPresented: $isAddingShow) {
            TextField(L10n.feedUrlPlaceholder, text: $feedText)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.URL)
            Button(L10n.add) { Task { await addShow() } }
            Button(L10n.cancel, role: .cancel) { feedText = "" }
        } message: {
            Text(L10n.addShowMessage)
        }
        .alert(L10n.addShowFailed, isPresented: .init { addError != nil } set: { if !$0 { addError = nil } }) {
            Button(L10n.done) {}
        } message: {
            Text(addError ?? "")
        }
    }

    private func addShow() async {
        defer { feedText = "" }
        guard let url = MediaLibrary.feedURL(from: feedText) else { return addError = L10n.invalidFeedUrl }
        do {
            try await library.addShow(url)
        } catch {
            addError = error.localizedDescription
        }
    }
}

/// A show's artwork, title and author, or its feed's host while it loads and why it failed.
struct MediaShowRow: View {
    let show: MediaShow

    var body: some View {
        HStack(spacing: 12) {
            MediaArtwork(url: feed?.imageURL, size: 56)
            VStack(alignment: .leading, spacing: 4) {
                Text(show.title ?? show.feedURL.host() ?? show.feedURL.absoluteString)
                    .font(.headline)
                    .lineLimit(2)
                Group {
                    switch show.state {
                    case .loading:
                        Text(L10n.showLoading)
                    case .failed:
                        Text(L10n.showFailed).foregroundStyle(.red)
                    case let .loaded(feed):
                        if let author = feed.author { Text(author) }
                    }
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var feed: RSSFeed? {
        if case let .loaded(feed) = show.state { feed } else { nil }
    }
}

#if DEBUG
#Preview {
    MediaCenterPreviewCatalog.shows.view
}
#endif
