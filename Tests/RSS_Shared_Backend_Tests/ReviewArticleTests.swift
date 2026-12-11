import Foundation
@testable import RSS_Shared_Backend
import Testing

struct ReviewArticleTests {
    @Test func parsesTheCriticAndTheThumbnailIGNWritesAsText() throws {
        let item = try #require(try ignReviewsFixtureFeed().items.first)
        #expect(item.title == "The Debut Review")
        #expect(item.author == "Arnold T. Blumberg")
        #expect(item.imageURL?.absoluteString == "https://assets-prd.ignimgs.com/2026/12/10/thedebut-still02r-1796930498074.jpg")
    }

    @Test func readsTheMRSSThumbnailURLAttribute() throws {
        let item = try #require(try parseFeed(item: """
        <title>A</title><media:thumbnail xmlns:media="http://search.yahoo.com/mrss/" url="https://example.com/a.jpg"/>
        """).items.first)
        #expect(item.imageURL?.absoluteString == "https://example.com/a.jpg")
    }

    @Test func prefersTheItunesImageAndFallsBackToTheItunesAuthor() throws {
        let item = try #require(try parseFeed(item: """
        <title>A</title><itunes:author>Host</itunes:author><itunes:image href="https://example.com/itunes.jpg"/>
        <media:thumbnail xmlns:media="http://search.yahoo.com/mrss/">https://example.com/media.jpg</media:thumbnail>
        """).items.first)
        #expect(item.author == "Host")
        #expect(item.imageURL?.absoluteString == "https://example.com/itunes.jpg")
    }

    @Test func mapsEveryItemWithALink() throws {
        let feed = try ignReviewsFixtureFeed()
        #expect(feed.title == "IGN Reviews")
        #expect(feed.articles.count == 4)

        let dune = try #require(feed.articles.first { $0.title == "Dune: Part 3 Review" })
        #expect(dune.id == "1083cc51-5c99-43d0-9c1a-bfc7190643f5")
        #expect(dune.link.absoluteString == "https://www.ign.com/articles/dune-part-3-review")
        #expect(dune.site == "ign.com")
        #expect(dune.author == "Tom Jorgensen")
        #expect(dune.summary?.hasPrefix("Dune: Part 3 is a grand if flawed finale") == true)
        #expect(dune.publishedAt == Date(timeIntervalSince1970: 1_796_853_600))
        #expect(dune.imageURL?.absoluteString == "https://assets-prd.ignimgs.com/2026/12/03/dun3-11092rv2-1796335715504.webp")
        #expect(feed.articles.last?.summary == nil)
    }

    @Test func skipsItemsWithoutALinkAndFallsBackToTheLinkAsID() throws {
        #expect(try parseFeed(item: "<title>A</title>").articles.isEmpty)
        let article = try #require(try parseFeed(item: "<title>A</title><link>https://example.com/a</link>").articles.first)
        #expect(article.id == "https://example.com/a")
        #expect(article.site == "example.com")
    }

    @Test func readsSlashFilmsCriticThumbnailAndDecodedSummary() throws {
        let feed = try slashFilmFixtureFeed()
        #expect(feed.articles.count == 3)

        let dune = try #require(feed.articles.first)
        #expect(dune.title == "Dune: Part Three Review: A Massive, Awe-Inspiring, Unsatisfying Conclusion")
        #expect(dune.author == "Chris Evangelista")
        #expect(dune.site == "slashfilm.com")
        #expect(dune.summary?.hasSuffix("worth seeing on the big screen. Here's our review.") == true)
        #expect(dune.imageURL?.absoluteString.hasSuffix("/l-intro-1796924520.jpg") == true)
    }

    @Test(arguments: [
        ("staff@slashfilm.com (Chris Evangelista)", "Chris Evangelista"),
        ("Jane Doe", "Jane Doe"),
        ("critic@example.com", "critic@example.com"),
    ])
    func keepsTheNameOfAnRSSAuthor(author: String, name: String) throws {
        #expect(try parseFeed(item: "<title>A</title><author>\(author)</author>").items.first?.author == name)
    }

    @Test func decodesHTMLEntitiesLeftInsideCDATA() throws {
        let article = try #require(try parseFeed(item: """
        <title><![CDATA[Ocean&#39;s 14 &amp; Co &#x2014; &quot;Heist&quot; Review]]></title><link>https://example.com/a</link>
        <description><![CDATA[&lt;3 &#128512; &#xZZ; &unknown;]]></description>
        """).articles.first)
        #expect(article.title == "Ocean's 14 & Co — \"Heist\" Review")
        #expect(article.summary == "<3 😀 &#xZZ; &unknown;")
    }

    @Test func matcherFindsSlashFilmsReviewByTheTitleBeforeReviewColon() throws {
        let articles = try slashFilmFixtureFeed().articles
        #expect(PodcastReviewMatcher.review(of: "Dune: Part Three", in: articles)?.author == "Chris Evangelista")
        #expect(PodcastReviewMatcher.review(of: "The Debut", in: articles)?.author == "Nina Starner")
        #expect(PodcastReviewMatcher.review(of: "Dune", in: articles) == nil)
        #expect(PodcastReviewMatcher.review(of: "Violent Night", in: articles) == nil)
    }

    @Test func matcherFindsTheFilmsArticleAndNotTheShowRecap() throws {
        let articles = try ignReviewsFixtureFeed().articles
        #expect(PodcastReviewMatcher.review(of: "Dune: Part 3", in: articles)?.author == "Tom Jorgensen")
        #expect(PodcastReviewMatcher.review(of: "Ink", in: articles)?.title == "Ink Review")
        #expect(PodcastReviewMatcher.review(of: "Percy Jackson and the Olympians", in: articles) == nil)
    }
}
