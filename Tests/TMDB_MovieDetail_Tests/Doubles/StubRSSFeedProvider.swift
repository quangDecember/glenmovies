import Foundation
import RSS_Shared_Backend

/// Stands in for IGN's podcast and written review feeds, so the review lookups never download anything.
final class StubRSSFeedProvider: RSSFeedProviding, @unchecked Sendable {
    var result: Result<RSSFeed, Error>

    private(set) var requestedURLs: [URL] = []

    init(result: Result<RSSFeed, Error> = .success(.stub())) {
        self.result = result
    }

    func feed(at url: URL) async throws -> RSSFeed {
        requestedURLs.append(url)
        // A cancelled caller gets an error, as it would from URLSession.
        try Task.checkCancellation()
        return try result.get()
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
