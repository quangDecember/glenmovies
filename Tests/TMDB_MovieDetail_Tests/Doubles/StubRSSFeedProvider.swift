import Foundation
import RSS_Shared_Backend

/// Stands in for IGN's podcast and the written review feeds, so the review lookups never download anything.
final class StubRSSFeedProvider: RSSFeedProviding, @unchecked Sendable {
    /// The answer for every feed without one in `results`.
    var result: Result<RSSFeed, Error>
    /// Answers for particular feeds.
    var results: [URL: Result<RSSFeed, Error>]

    /// Every feed asked for, in the order the requests arrived.
    var requestedURLs: [URL] {
        lock.withLock { urls }
    }

    // The written reviews view model asks for its feeds concurrently.
    private let lock = NSLock()
    private var urls: [URL] = []

    init(result: Result<RSSFeed, Error> = .success(.stub()), results: [URL: Result<RSSFeed, Error>] = [:]) {
        self.result = result
        self.results = results
    }

    func feed(at url: URL) async throws -> RSSFeed {
        lock.withLock { urls.append(url) }
        // A cancelled caller gets an error, as it would from URLSession.
        try Task.checkCancellation()
        return try (results[url] ?? result).get()
    }
}

extension RSSFeed {
    /// A review show with one playable episode per title. The TV show comes before the movie, so a match on
    /// "Superman" that isn't exact would pick it.
    static func stub(
        titles: [String] = ["Clayface Review", "Superman & Lois Season 4 Review", "Superman Review"]
    ) -> RSSFeed {
        RSSFeed(title: "IGN Movie Reviews", items: titles.map { .stub(title: $0) })
    }

    /// A written reviews feed with one article per title, the TV recap before the movie like `stub(titles:)`.
    static func articlesStub(
        titles: [String] = ["Clayface Review", "Superman & Lois Season 4 Review", "Superman Review"]
    ) -> RSSFeed {
        RSSFeed(title: "IGN Reviews", items: titles.map { .stub(title: $0, link: URL(string: "https://www.ign.com/articles")?.appending(path: $0)) })
    }

    /// /Film's movie reviews feed, its titles carrying a verdict after "Review:".
    static func slashFilmStub(
        titles: [String] = ["Superman Review: A Sample Verdict", "Dune: Part Three Review: Another Sample Verdict"]
    ) -> RSSFeed {
        RSSFeed(title: "/Film", items: titles.map { .stub(title: $0, link: URL(string: "https://www.slashfilm.com")?.appending(path: $0)) })
    }
}

extension RSSItem {
    /// A playable episode, and an article too when it has a `link`.
    static func stub(title: String, guid: String? = nil, link: URL? = nil, publishedAt: Date? = nil) -> RSSItem {
        RSSItem(
            guid: guid ?? title,
            title: title,
            link: link,
            publishedAt: publishedAt,
            enclosure: RSSEnclosure(url: URL(fileURLWithPath: "/\(guid ?? title).mp3"))
        )
    }
}
