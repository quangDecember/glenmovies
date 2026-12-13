import SwiftUI

/// Media Center: the library and each show's episodes, with the mini player along the bottom and Now Playing and
/// Up Next in a sheet. Loads every show when it first appears.
public struct MediaCenterView: View {
    let library: MediaLibrary
    let queue: MediaQueue

    @State private var isShowingNowPlaying = false

    /// The screen for `library`, playing and queueing on `queue`.
    public init(library: MediaLibrary, queue: MediaQueue) {
        self.library = library
        self.queue = queue
    }

    public var body: some View {
        NavigationStack {
            MediaShowsView(library: library) { isShowingNowPlaying = true }
                .navigationDestination(for: URL.self) { feedURL in
                    MediaShowEpisodesView(library: library, feedURL: feedURL, queue: queue)
                }
        }
        .safeAreaInset(edge: .bottom) {
            MediaMiniPlayer(queue: queue) { isShowingNowPlaying = true }
        }
        .sheet(isPresented: $isShowingNowPlaying) {
            MediaNowPlayingView(queue: queue)
        }
        .task { await library.refresh() }
    }
}

#if DEBUG
#Preview {
    MediaCenterPreviewCatalog.mediaCenter.view
}
#endif
