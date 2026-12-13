import RSS_Shared_Backend
import SwiftUI

/// One show's episodes, each playable and queueable; pull to refresh.
public struct MediaShowEpisodesView: View {
    let library: MediaLibrary
    let feedURL: URL
    let queue: MediaQueue

    /// The episodes of the show at `feedURL` in `library`, played and queued on `queue`.
    public init(library: MediaLibrary, feedURL: URL, queue: MediaQueue) {
        self.library = library
        self.feedURL = feedURL
        self.queue = queue
    }

    public var body: some View {
        let show = library.show(feedURL)
        List(show?.episodes ?? []) { episode in
            MediaEpisodeRow(episode: episode, queue: queue)
        }
        .overlay {
            switch show?.state {
            case .loading, nil:
                ProgressView(L10n.showLoading)
            case let .failed(message):
                ContentUnavailableView {
                    Label(L10n.showFailed, systemImage: "exclamationmark.triangle")
                } description: {
                    Text(message)
                } actions: {
                    Button(L10n.retry) { Task { await library.retry(feedURL) } }
                }
            case .loaded where show?.episodes.isEmpty == true:
                ContentUnavailableView(L10n.noEpisodes, systemImage: "mic.slash")
            case .loaded:
                EmptyView()
            }
        }
        .navigationTitle(show?.title ?? feedURL.host() ?? "")
        .refreshable { await library.refresh(feedURL) }
    }
}

#if DEBUG
#Preview("Loaded") {
    MediaCenterPreviewCatalog.showEpisodes.view
}

#Preview("Failed") {
    MediaCenterPreviewCatalog.showFailed.view
}
#endif
