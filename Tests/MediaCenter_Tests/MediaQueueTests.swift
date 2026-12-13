import Foundation
@testable import MediaCenter
import Podcast_Player
import RSS_Shared_Backend
import Testing

@MainActor
final class FakeAudioEngine: PodcastAudioEngine {
    var onEvent: (@MainActor (PodcastAudioEvent) -> Void)?
    private(set) var loaded: [URL] = []

    func load(_ url: URL) { loaded.append(url) }
    func play() {}
    func pause() {}
    func seek(to _: TimeInterval) {}
    func stop() {}

    func send(_ event: PodcastAudioEvent) {
        onEvent?(event)
    }
}

func episode(_ id: String) -> PodcastEpisode {
    PodcastEpisode(id: id, title: "\(id) Review", audioURL: URL(fileURLWithPath: "/\(id).mp3"), podcastTitle: "IGN")
}

let superman = episode("superman")
let clayface = episode("clayface")
let batman = episode("batman")

@MainActor
struct MediaQueueTests {
    private let engine = FakeAudioEngine()
    private let store = InMemoryMediaCenterStore()
    private let queue: MediaQueue

    init() {
        queue = MediaQueue(engine: engine, store: store)
    }

    @Test func playLastAppendsInOrder() {
        queue.playLast(superman)
        queue.playLast(clayface)
        #expect(queue.upNext == [superman, clayface])
        #expect(queue.isQueued(clayface))
        #expect(!queue.isQueued(batman))
    }

    @Test func playNextGoesOnTop() {
        queue.playLast(superman)
        queue.playNext(clayface)
        #expect(queue.upNext == [clayface, superman])
    }

    @Test func queueingAQueuedEpisodeMovesItInsteadOfDuplicating() {
        queue.playLast(superman)
        queue.playLast(clayface)
        queue.playNext(clayface)
        #expect(queue.upNext == [clayface, superman])
        queue.playLast(clayface)
        #expect(queue.upNext == [superman, clayface])
    }

    @Test func theCurrentEpisodeCannotBeQueued() {
        queue.play(superman)
        queue.playNext(superman)
        queue.playLast(superman)
        #expect(queue.upNext.isEmpty)
    }

    @Test func playingAQueuedEpisodeTakesItOutOfUpNext() {
        queue.playLast(superman)
        queue.playLast(clayface)
        queue.play(clayface)
        #expect(queue.player.currentEpisode == clayface)
        #expect(queue.upNext == [superman])
    }

    @Test func theEndOfAnEpisodeStartsTheTopOfUpNext() {
        queue.play(superman)
        queue.playLast(clayface)
        queue.playLast(batman)
        engine.send(.ready(duration: 600))

        engine.send(.finished)

        #expect(queue.player.currentEpisode == clayface)
        #expect(queue.player.state == .loading)
        #expect(queue.upNext == [batman])
        #expect(engine.loaded == [superman.audioURL, clayface.audioURL])
    }

    @Test func theEndOfTheLastEpisodeLeavesThePlayerIdle() {
        queue.play(superman)
        engine.send(.ready(duration: 600))

        engine.send(.finished)

        #expect(queue.player.state == .idle)
        #expect(queue.player.currentEpisode == nil)
        #expect(store.queue.isEmpty)
    }

    @Test func nextSkipsToTheTopOfUpNext() {
        queue.play(superman)
        queue.playLast(clayface)
        queue.playNextInQueue()
        #expect(queue.player.currentEpisode == clayface)
        #expect(queue.upNext.isEmpty)
    }

    @Test func togglePlayPausePausesTheCurrentAndPlaysAnyOther() {
        queue.playLast(clayface)
        queue.togglePlayPause(superman)
        engine.send(.ready(duration: nil))
        #expect(queue.player.state == .playing)

        queue.togglePlayPause(superman)
        #expect(queue.player.state == .paused)

        queue.togglePlayPause(clayface)
        #expect(queue.player.currentEpisode == clayface)
        #expect(queue.upNext.isEmpty)
    }

    @Test func moveRemoveAndClearEditUpNext() {
        [superman, clayface, batman].forEach(queue.playLast)

        queue.move(fromOffsets: [2], toOffset: 0)
        #expect(queue.upNext == [batman, superman, clayface])

        queue.remove(atOffsets: [1])
        #expect(queue.upNext == [batman, clayface])

        queue.remove(batman)
        #expect(queue.upNext == [clayface])

        queue.clear()
        #expect(queue.upNext.isEmpty)
    }

    @Test func everyChangeIsSavedWithTheCurrentEpisodeOnTop() {
        queue.playLast(clayface)
        #expect(store.queue == [clayface])

        queue.play(superman)
        queue.playLast(batman)
        #expect(store.queue == [superman, clayface, batman])
    }

    @Test func aNewQueueRestoresTheSavedOneAsUpNext() {
        let store = InMemoryMediaCenterStore(queue: [superman, clayface])
        let queue = MediaQueue(engine: FakeAudioEngine(), store: store)
        #expect(queue.upNext == [superman, clayface])
        #expect(queue.player.state == .idle)
    }
}
