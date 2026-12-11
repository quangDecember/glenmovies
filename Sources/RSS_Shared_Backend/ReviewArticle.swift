import Foundation

/// A written review: an RSS item that links to an article, like the entries of IGN's and /Film's reviews feeds.
/// The title and summary come with HTML entities decoded.
public struct ReviewArticle: Identifiable, Hashable, Sendable {
    /// The item's id: its guid, else its link.
    public let id: String
    /// The article title, e.g. "Dune: Part 3 Review".
    public let title: String
    /// `<description>`, falling back to `<itunes:summary>`: the verdict in a sentence or two.
    public let summary: String?
    /// The article on the publisher's site.
    public let link: URL
    /// The critic.
    public let author: String?
    /// When the article was published.
    public let publishedAt: Date?
    /// The article's lead image.
    public let imageURL: URL?

    /// The publisher's site without "www.", e.g. "ign.com".
    public var site: String? {
        link.host().map { $0.hasPrefix("www.") ? String($0.dropFirst(4)) : $0 }
    }

    /// Creates an article; previews and tests build these by hand.
    public init(
        id: String,
        title: String,
        summary: String? = nil,
        link: URL,
        author: String? = nil,
        publishedAt: Date? = nil,
        imageURL: URL? = nil
    ) {
        self.id = id
        self.title = title
        self.summary = summary
        self.link = link
        self.author = author
        self.publishedAt = publishedAt
        self.imageURL = imageURL
    }

    /// The article for `item`, or nil when it has no link to open.
    public init?(item: RSSItem) {
        guard let link = item.link else { return nil }
        self.init(
            id: item.guid ?? link.absoluteString,
            title: item.title.decodingHTMLEntities,
            summary: (item.description ?? item.summary)?.decodingHTMLEntities,
            link: link,
            author: item.author,
            publishedAt: item.publishedAt,
            imageURL: item.imageURL
        )
    }
}

private extension String {
    /// "Here&#39;s" → "Here's": /Film writes HTML entities inside CDATA, where the XML parser leaves them as they are.
    var decodingHTMLEntities: String {
        replacing(#/&#([xX]?)([0-9a-fA-F]+);/#) { match in
            UInt32(match.2, radix: match.1.isEmpty ? 10 : 16).flatMap(Unicode.Scalar.init).map { String(Character($0)) } ?? String(match.0)
        }
        .replacingOccurrences(of: "&quot;", with: "\"")
        .replacingOccurrences(of: "&apos;", with: "'")
        .replacingOccurrences(of: "&lt;", with: "<")
        .replacingOccurrences(of: "&gt;", with: ">")
        .replacingOccurrences(of: "&amp;", with: "&")
    }
}

public extension RSSFeed {
    /// Every item that links to an article, in feed order.
    var articles: [ReviewArticle] {
        items.compactMap(ReviewArticle.init)
    }
}

#if DEBUG
public extension ReviewArticle {
    /// A sample review for previews; nothing it points at is loaded except the image, which may fail offline.
    static let preview = ReviewArticle(
        id: "preview-dune-part-3",
        title: "Dune: Part 3 Review",
        summary: "A grand if flawed finale to Denis Villeneuve’s epic sci-fi trilogy, with excellently rendered mythology and a conspiracy plot that gets too unwieldy for its own good.",
        link: URL(string: "https://www.ign.com/articles/dune-part-3-review")!,
        author: "Tom Jorgensen",
        publishedAt: Date(timeIntervalSince1970: 1_796_853_600),
        imageURL: URL(string: "https://assets-prd.ignimgs.com/2026/12/03/dun3-11092rv2-1796335715504.webp")
    )

    /// A few sample reviews for list previews, starting with `preview`.
    static let previews = [
        preview,
        ReviewArticle(
            id: "preview-ink",
            title: "Ink Review",
            summary: "Danny Boyle studies tabloid journalism as Martin Scorsese would the mob.",
            link: URL(string: "https://www.ign.com/articles/ink-movie-review")!,
            author: "Jim Vejvoda",
            publishedAt: Date(timeIntervalSince1970: 1_796_914_800)
        ),
        ReviewArticle(
            id: "preview-long",
            title: "The Further Mis-Adventures of Cliff Booth Review, a Very Long Article Title That Wraps",
            link: URL(string: "https://www.ign.com/articles/preview-long")!
        ),
    ]
}
#endif
