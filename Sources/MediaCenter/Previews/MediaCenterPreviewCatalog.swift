#if DEBUG
import Podcast_Player
import RSS_Shared_Backend
import SwiftUI

/// Every Media Center preview as a whole screen of its own, so Xcode's canvas and the demo's Components tab render
/// the same thing. Episodes are samples, players are silent and stores are in memory: nothing loads or plays.
public enum MediaCenterPreviewCatalog: String, CaseIterable, Identifiable {
    public var id: String {
        rawValue
    }

    case playbackIcons
    case episodeRows
    case miniPlayerPlaying
    case miniPlayerQueued
    case nowPlaying
    case nowPlayingEmpty
    case shows
    case showEpisodes
    case showFailed
    case mediaCenter

    @MainActor @ViewBuilder
    public var view: some View {
        switch self {
        case .playbackIcons:
            HStack(spacing: 24) {
                MediaPlaybackIcon(mode: .play)
                MediaPlaybackIcon(mode: .loading)
                MediaPlaybackIcon(mode: .pause)
            }
            .foregroundStyle(.tint)
        case .episodeRows:
            List(PodcastEpisode.previews) { MediaEpisodeRow(episode: $0, queue: Self.queue) }
        case .miniPlayerPlaying:
            Color.clear.safeAreaInset(edge: .bottom) { MediaMiniPlayer(queue: Self.queue) {} }
        case .miniPlayerQueued:
            Color.clear.safeAreaInset(edge: .bottom) { MediaMiniPlayer(queue: .preview(upNext: PodcastEpisode.previews)) {} }
        case .nowPlaying:
            MediaNowPlayingView(queue: Self.queue)
        case .nowPlayingEmpty:
            MediaNowPlayingView(queue: .preview())
        case .shows:
            NavigationStack { MediaShowsView(library: .preview(), openUpNext: {}) }
        case .showEpisodes:
            NavigationStack {
                MediaShowEpisodesView(library: .preview(), feedURL: MediaLibrary.defaultFeeds[0], queue: Self.queue)
            }
        case .showFailed:
            NavigationStack {
                MediaShowEpisodesView(library: .preview(failing: true), feedURL: MediaLibrary.defaultFeeds[0], queue: .preview())
            }
        case .mediaCenter:
            MediaCenterView(library: .preview(), queue: Self.queue)
        }
    }

    /// One queue for the screens that share it: the first sample playing, the other two up next.
    @MainActor private static let queue = MediaQueue.preview(.playing, upNext: Array(PodcastEpisode.previews.dropFirst()))
}

public extension MediaQueue {
    /// A silent, in-memory queue: `current` in `state`, `elapsed` seconds in, with `upNext` after it.
    static func preview(
        _ state: PodcastPlaybackState = .idle,
        current: PodcastEpisode = .preview,
        elapsed: TimeInterval = 125,
        upNext: [PodcastEpisode] = []
    ) -> MediaQueue {
        let engine = PodcastSilentAudioEngine()
        let queue = MediaQueue(engine: engine, store: InMemoryMediaCenterStore(queue: upNext))
        guard state != .idle else { return queue }
        queue.player.play(current)
        switch state {
        case .playing, .paused:
            engine.onEvent?(.ready(duration: nil))
            engine.onEvent?(.time(elapsed))
            if state == .paused { queue.player.pause() }
        case let .failed(message):
            engine.onEvent?(.failed(message))
        case .idle, .loading:
            break
        }
        return queue
    }
}

public extension MediaLibrary {
    /// An in-memory library already holding the sample show, or one that failed to load when `failing`.
    static func preview(failing: Bool = false) -> MediaLibrary {
        let library = MediaLibrary(feedProvider: PreviewFeedProvider(failing: failing), store: InMemoryMediaCenterStore())
        let feedURL = defaultFeeds[0]
        library.shows = [failing ? MediaShow(feedURL: feedURL) : MediaShow(feedURL: feedURL, feed: .mediaCenterPreview)]
        if failing { library.shows[0].fail(URLError(.notConnectedToInternet).localizedDescription) }
        return library
    }
}

public extension RSSFeed {
    /// A show made of the sample episodes.
    static let mediaCenterPreview = RSSFeed(
        title: "IGN Movie Reviews",
        author: "IGN",
        items: PodcastEpisode.previews.map {
            RSSItem(
                guid: $0.id,
                title: $0.title,
                summary: $0.summary,
                publishedAt: $0.publishedAt,
                duration: $0.duration,
                enclosure: RSSEnclosure(url: $0.audioURL)
            )
        }
    )
}

/// Serves the sample show for any URL, or fails offline.
struct PreviewFeedProvider: RSSFeedProviding {
    var failing = false

    func feed(at _: URL) async throws -> RSSFeed {
        if failing { throw URLError(.notConnectedToInternet) }
        return .mediaCenterPreview
    }
}
#endif
