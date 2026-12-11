import Foundation

/// What `PodcastReviewMatcher` reads from a review.
public protocol ReviewMatchable {
    /// "<Movie Title> Review", or just the movie title.
    var title: String { get }
    /// Breaks ties between reviews of films that share a title.
    var publishedAt: Date? { get }
}

extension PodcastEpisode: ReviewMatchable {}
extension ReviewArticle: ReviewMatchable {}

/// Finds a movie's review in a feed whose items are titled "<Movie Title> Review", like IGN's podcast episodes
/// and written reviews, or "<Movie Title> Review: <verdict>", like /Film's.
public enum PodcastReviewMatcher {
    /// The review of `movieTitle`, or nil.
    ///
    /// Titles must be equal once a trailing "Review", or "Review:" and what follows it, is dropped, ignoring case,
    /// accents, punctuation and "&" versus
    /// "and", so "Superman & Lois Season 4 Review" never passes for "Superman". When the feed reviewed two films
    /// of the same title, the review published closest to `releaseDate` wins, or the newest one without it.
    public static func review<Review: ReviewMatchable>(
        of movieTitle: String,
        releasedOn releaseDate: Date? = nil,
        in reviews: [Review]
    ) -> Review? {
        let title = normalized(movieTitle)
        guard !title.isEmpty else { return nil }
        let matches = reviews.filter { reviewedTitle(of: $0.title) == title }
        guard let releaseDate else {
            return matches.max { ($0.publishedAt ?? .distantPast) < ($1.publishedAt ?? .distantPast) }
        }
        return matches.min { distance($0, from: releaseDate) < distance($1, from: releaseDate) }
    }

    /// "Superman & Lois: Review" → "superman and lois"; /Film's "Dune: Part Three Review: A Massive Conclusion"
    /// → "dune part three", since its verdict follows "Review:".
    static func reviewedTitle(of reviewTitle: String) -> String {
        let head = reviewTitle.range(of: " review:", options: .caseInsensitive).map { String(reviewTitle[..<$0.lowerBound]) }
        let title = normalized(head ?? reviewTitle)
        let suffix = " review"
        return title.hasSuffix(suffix) ? String(title.dropLast(suffix.count)) : title
    }

    /// Lowercased, accents and punctuation removed, "&" spelled out, words single-spaced.
    static func normalized(_ title: String) -> String {
        title.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .replacingOccurrences(of: "&", with: " and ")
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    private static func distance(_ review: some ReviewMatchable, from date: Date) -> TimeInterval {
        abs((review.publishedAt ?? .distantPast).timeIntervalSince(date))
    }
}
