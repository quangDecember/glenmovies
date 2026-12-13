#if DEBUG
import Foundation
import RSS_Shared_Backend

/// Offline, silent mode for UI tests: bundled feeds, an audio engine that makes no sound, and an in-memory store,
/// so every launch starts with the default library and an empty Up Next.
enum DemoFixtures {
    /// UI tests launch the app with this argument.
    static let launchArgument = "-MediaCenterDemoFixtures"
    /// The one URL besides IGN's that the fixture provider serves, for adding a show.
    static let extraShowURL = URL(string: "https://example.com/fixture-show.xml")!

    static var isEnabled: Bool {
        ProcessInfo.processInfo.arguments.contains(launchArgument)
    }
}

/// Serves the trimmed IGN feed bundled with the app, a small second show at `DemoFixtures.extraShowURL`, and fails
/// for any other URL as an unknown host would.
nonisolated struct FixtureRSSFeedProvider: RSSFeedProviding {
    func feed(at url: URL) async throws -> RSSFeed {
        switch url {
        case PodcastFeed.ignMovieReviews:
            guard let file = Bundle.main.url(forResource: "ign-movie-review", withExtension: "xml") else {
                throw CocoaError(.fileNoSuchFile)
            }
            return try RSSParser().parse(Data(contentsOf: file))
        case DemoFixtures.extraShowURL:
            return RSSFeed(
                title: "Fixture Show",
                author: "Media Center Demo",
                items: (1...3).map {
                    RSSItem(
                        guid: "fixture-\($0)",
                        title: "Fixture Episode \($0)",
                        duration: TimeInterval(60 * $0),
                        enclosure: RSSEnclosure(url: URL(fileURLWithPath: "/dev/null"))
                    )
                }
            )
        default:
            throw URLError(.cannotFindHost)
        }
    }
}
#endif
