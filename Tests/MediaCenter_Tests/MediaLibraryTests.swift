import Foundation
@testable import MediaCenter
import RSS_Shared_Backend
import Testing

/// Serves `feeds` by URL and throws for anything else.
private struct StubFeedProvider: RSSFeedProviding {
    var feeds: [URL: RSSFeed] = [:]

    func feed(at url: URL) async throws -> RSSFeed {
        guard let feed = feeds[url] else { throw URLError(.badServerResponse) }
        return feed
    }
}

private let ign = URL(string: "https://feeds.example.com/ign")!
private let other = URL(string: "https://feeds.example.com/other")!
private let missing = URL(string: "https://feeds.example.com/missing")!

private let ignFeed = RSSFeed(
    title: "IGN Movie Reviews",
    author: "IGN",
    items: [
        RSSItem(guid: "superman", title: "Superman Review", enclosure: RSSEnclosure(url: URL(fileURLWithPath: "/superman.mp3"))),
        RSSItem(guid: "no-audio", title: "Show notes only"),
    ]
)
private let otherFeed = RSSFeed(title: "Other Show")

@MainActor
struct MediaLibraryTests {
    private let store = InMemoryMediaCenterStore()

    private func library(defaultFeeds: [URL] = [ign]) -> MediaLibrary {
        MediaLibrary(
            feedProvider: StubFeedProvider(feeds: [ign: ignFeed, other: otherFeed]),
            store: store,
            defaultFeeds: defaultFeeds
        )
    }

    @Test func startsWithTheDefaultsUntilShowsAreSaved() {
        #expect(library().shows.map(\.feedURL) == [ign])

        store.feedURLs = [other]
        #expect(library().shows.map(\.feedURL) == [other])
        #expect(library().shows.first?.state == .loading)
    }

    @Test func refreshLoadsEveryShowsPlayableEpisodes() async {
        let library = library(defaultFeeds: [ign, missing])

        await library.refresh()

        #expect(library.show(ign)?.state == .loaded(ignFeed))
        #expect(library.show(ign)?.title == "IGN Movie Reviews")
        #expect(library.show(ign)?.episodes.map(\.id) == ["superman"])
        guard case .failed = library.show(missing)?.state else {
            Issue.record("Expected the missing feed to fail")
            return
        }
    }

    @Test func aFailedRefreshKeepsTheLoadedFeed() async {
        let library = MediaLibrary(feedProvider: StubFeedProvider(), store: store, defaultFeeds: [ign])
        library.shows = [MediaShow(feedURL: ign, feed: ignFeed)]

        await library.refresh()

        #expect(library.show(ign)?.state == .loaded(ignFeed))
    }

    @Test func addingAShowLoadsItThenSavesIt() async throws {
        let library = library()

        try await library.addShow(other)

        #expect(library.shows.map(\.feedURL) == [ign, other])
        #expect(library.show(other)?.title == "Other Show")
        #expect(store.feedURLs == [ign, other])
    }

    @Test func aShowThatFailsToLoadIsNotAdded() async {
        let library = library()

        await #expect(throws: URLError.self) { try await library.addShow(missing) }

        #expect(library.shows.map(\.feedURL) == [ign])
        #expect(store.feedURLs == nil)
    }

    @Test func addingAShowTwiceKeepsOne() async throws {
        let library = library()
        try await library.addShow(ign)
        #expect(library.shows.count == 1)
    }

    @Test func removingAShowSavesTheRest() {
        store.feedURLs = [ign, other]
        let library = library()

        library.removeShows(atOffsets: [0])

        #expect(library.shows.map(\.feedURL) == [other])
        #expect(store.feedURLs == [other])
    }

    @Test(arguments: [
        ("https://feeds.megaphone.fm/ign-movie-review", "https://feeds.megaphone.fm/ign-movie-review"),
        ("  http://example.com/feed.xml\n", "http://example.com/feed.xml"),
        ("example.com/feed.xml", nil),
        ("ftp://example.com/feed.xml", nil),
        ("https://", nil),
        ("", nil),
    ] as [(String, String?)])
    func feedURLAcceptsOnlyWebAddresses(text: String, expected: String?) {
        #expect(MediaLibrary.feedURL(from: text)?.absoluteString == expected)
    }
}
