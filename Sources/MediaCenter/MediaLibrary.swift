import Foundation
import Observation
import RSS_Shared_Backend
import SwiftUI

/// A show in the library: its feed URL and what loading it gave.
public struct MediaShow: Identifiable, Equatable, Sendable {
    /// Where the show's feed is in loading.
    public enum State: Equatable, Sendable {
        /// The feed hasn't arrived yet.
        case loading
        /// The feed arrived; refreshing keeps it until a new one does.
        case loaded(RSSFeed)
        /// The feed never arrived.
        case failed(String)
    }

    /// The RSS feed, which identifies the show.
    public let feedURL: URL
    /// What loading the feed gave so far.
    public private(set) var state = State.loading
    /// The feed's playable episodes, newest first in most feeds; empty until it loads.
    public private(set) var episodes: [PodcastEpisode] = []

    public var id: URL {
        feedURL
    }

    /// The feed's title once it loads.
    public var title: String? {
        if case let .loaded(feed) = state { feed.title } else { nil }
    }

    /// A show whose feed is still loading.
    public init(feedURL: URL) {
        self.feedURL = feedURL
    }

    /// A show already loaded with `feed`.
    public init(feedURL: URL, feed: RSSFeed) {
        self.feedURL = feedURL
        apply(feed)
    }

    mutating func apply(_ feed: RSSFeed) {
        state = .loaded(feed)
        episodes = feed.episodes
    }

    /// Keeps a loaded feed through a failed refresh.
    mutating func fail(_ message: String) {
        if case .loaded = state { return }
        state = .failed(message)
    }
}

/// The shows the person follows, saved by feed URL, and their episodes. Starts with `defaultFeeds` until changed.
@MainActor @Observable
public final class MediaLibrary {
    /// What a new library holds: IGN's movie reviews.
    public static let defaultFeeds = [PodcastFeed.ignMovieReviews]

    /// The shows, in the order they were added.
    public internal(set) var shows: [MediaShow]

    private let feedProvider: any RSSFeedProviding
    private let store: any MediaCenterStore

    /// - Parameters:
    ///   - feedProvider: Downloads feeds; a stub in tests and previews.
    ///   - store: Restores the shows now and saves every change to them.
    ///   - defaultFeeds: The shows when `store` has none saved yet.
    public init(
        feedProvider: any RSSFeedProviding = RSSFeedService.shared,
        store: any MediaCenterStore = UserDefaultsMediaCenterStore(),
        defaultFeeds: [URL] = MediaLibrary.defaultFeeds
    ) {
        self.feedProvider = feedProvider
        self.store = store
        shows = (store.feedURLs ?? defaultFeeds).map(MediaShow.init(feedURL:))
    }

    /// An http or https URL from what the person typed, or nil.
    public static func feedURL(from text: String) -> URL? {
        guard let url = URL(string: text.trimmingCharacters(in: .whitespacesAndNewlines)),
              ["http", "https"].contains(url.scheme?.lowercased()), url.host?.isEmpty == false else { return nil }
        return url
    }

    /// The show for `feedURL`, if it is in the library.
    public func show(_ feedURL: URL) -> MediaShow? {
        shows.first { $0.feedURL == feedURL }
    }

    /// Downloads every show's feed at once.
    public func refresh() async {
        await withTaskGroup(of: Void.self) { group in
            for show in shows {
                group.addTask { await self.refresh(show.feedURL) }
            }
        }
    }

    /// Downloads one show's feed.
    public func refresh(_ feedURL: URL) async {
        do {
            let feed = try await feedProvider.feed(at: feedURL)
            update(feedURL) { $0.apply(feed) }
        } catch {
            update(feedURL) { $0.fail(error.localizedDescription) }
        }
    }

    /// Shows a failed show's spinner again, then downloads it.
    public func retry(_ feedURL: URL) async {
        update(feedURL) { $0 = MediaShow(feedURL: feedURL) }
        await refresh(feedURL)
    }

    /// Adds the show at `feedURL` once its feed loads; a show already in the library is left alone.
    /// - Throws: Whatever loading the feed threw; nothing is added then.
    public func addShow(_ feedURL: URL) async throws {
        guard show(feedURL) == nil else { return }
        let feed = try await feedProvider.feed(at: feedURL)
        guard show(feedURL) == nil else { return }
        shows.append(MediaShow(feedURL: feedURL, feed: feed))
        save()
    }

    /// Takes these positions out of the library, as `List`'s `onDelete` reports them.
    public func removeShows(atOffsets offsets: IndexSet) {
        shows.remove(atOffsets: offsets)
        save()
    }

    private func update(_ feedURL: URL, _ change: (inout MediaShow) -> Void) {
        guard let index = shows.firstIndex(where: { $0.feedURL == feedURL }) else { return }
        change(&shows[index])
    }

    private func save() {
        store.feedURLs = shows.map(\.feedURL)
    }
}
