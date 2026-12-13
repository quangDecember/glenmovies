import Foundation
import RSS_Shared_Backend

/// Keeps the library's shows and the queue between launches. Wraps `UserDefaults` so tests and previews use memory.
@MainActor
public protocol MediaCenterStore: AnyObject {
    /// The episode that was playing, then Up Next, in order.
    var queue: [PodcastEpisode] { get set }
    /// The shows' feed URLs; nil until first saved, so the library starts with its defaults.
    var feedURLs: [URL]? { get set }
}

/// Saves to `UserDefaults`, episodes as JSON.
@MainActor
public final class UserDefaultsMediaCenterStore: MediaCenterStore {
    private enum Key {
        static let queue = "mediaCenter.queue"
        static let feedURLs = "mediaCenter.feedURLs"
    }

    private let defaults: UserDefaults

    /// Saves to `defaults`.
    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public var queue: [PodcastEpisode] {
        get {
            defaults.data(forKey: Key.queue)
                .flatMap { try? JSONDecoder().decode([StoredEpisode].self, from: $0) }?
                .map(\.episode) ?? []
        }
        set { defaults.set(try? JSONEncoder().encode(newValue.map(StoredEpisode.init)), forKey: Key.queue) }
    }

    public var feedURLs: [URL]? {
        get { defaults.stringArray(forKey: Key.feedURLs)?.compactMap(URL.init(string:)) }
        set { defaults.set(newValue?.map(\.absoluteString), forKey: Key.feedURLs) }
    }
}

/// `PodcastEpisode`'s fields, which `Codable` can't be added to from this module.
private struct StoredEpisode: Codable {
    let id: String
    let title: String
    let summary: String?
    let publishedAt: Date?
    let duration: TimeInterval?
    let audioURL: URL
    let artworkURL: URL?
    let podcastTitle: String

    init(_ episode: PodcastEpisode) {
        id = episode.id
        title = episode.title
        summary = episode.summary
        publishedAt = episode.publishedAt
        duration = episode.duration
        audioURL = episode.audioURL
        artworkURL = episode.artworkURL
        podcastTitle = episode.podcastTitle
    }

    var episode: PodcastEpisode {
        PodcastEpisode(
            id: id,
            title: title,
            summary: summary,
            publishedAt: publishedAt,
            duration: duration,
            audioURL: audioURL,
            artworkURL: artworkURL,
            podcastTitle: podcastTitle
        )
    }
}

#if DEBUG
/// Forgets everything on relaunch: previews, tests and the demo's fixture mode.
@MainActor
public final class InMemoryMediaCenterStore: MediaCenterStore {
    public var queue: [PodcastEpisode]
    public var feedURLs: [URL]?

    /// Starts with `queue` and `feedURLs`.
    public init(queue: [PodcastEpisode] = [], feedURLs: [URL]? = nil) {
        self.queue = queue
        self.feedURLs = feedURLs
    }
}
#endif
