import Foundation

/// The written review feeds the app knows about, in one place.
public enum ReviewFeed {
    /// IGN's reviews of films, shows, games and comics, newest 20, titled "<Title> Review".
    public static let ign = URL(string: "https://feeds.feedburner.com/ign/reviews")!

    /// /Film's movie reviews, newest 20, titled "<Title> Review: <verdict>".
    public static let slashFilm = URL(string: "https://www.slashfilm.com/category/movie-reviews/feed/")!

    /// Every written review feed, in the order the movie page shows their reviews.
    public static let all = [ign, slashFilm]
}
