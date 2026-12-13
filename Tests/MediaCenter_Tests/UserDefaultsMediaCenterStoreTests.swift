import Foundation
@testable import MediaCenter
import RSS_Shared_Backend
import Testing

@MainActor
struct UserDefaultsMediaCenterStoreTests {
    private let suiteName = "MediaCenterTests.\(UUID().uuidString)"
    private let defaults: UserDefaults

    init() throws {
        defaults = try #require(UserDefaults(suiteName: suiteName))
    }

    @Test func startsEmpty() {
        let store = UserDefaultsMediaCenterStore(defaults: defaults)
        #expect(store.queue.isEmpty)
        #expect(store.feedURLs == nil)
        defaults.removePersistentDomain(forName: suiteName)
    }

    @Test func keepsEveryEpisodeFieldAndTheFeedsAcrossInstances() {
        let full = PodcastEpisode(
            id: "superman",
            title: "Superman Review",
            summary: "Our critic weighs in.",
            publishedAt: Date(timeIntervalSince1970: 1_752_147_000),
            duration: 557,
            audioURL: URL(string: "https://example.com/superman.mp3")!,
            artworkURL: URL(string: "https://example.com/art.jpg")!,
            podcastTitle: "IGN Movie Reviews"
        )
        let feeds = [URL(string: "https://example.com/feed.xml")!]

        let store = UserDefaultsMediaCenterStore(defaults: defaults)
        store.queue = [full, clayface]
        store.feedURLs = feeds

        let reopened = UserDefaultsMediaCenterStore(defaults: defaults)
        #expect(reopened.queue == [full, clayface])
        #expect(reopened.feedURLs == feeds)
        defaults.removePersistentDomain(forName: suiteName)
    }
}
