import Foundation

/// The written review feeds the app knows about, in one place.
public enum ReviewFeed {
    /// IGN's reviews of films, shows, games and comics, newest 20, titled "<Title> Review".
    public static let ign = URL(string: "https://feeds.feedburner.com/ign/reviews")!
}
