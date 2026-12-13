import Foundation
import Observation
import Podcast_Player
import RSS_Shared_Backend
import SwiftUI

/// Up Next, the way Apple Podcasts does it: the playing episode plus an ordered list of what plays after it.
/// When an episode ends, the first one in Up Next starts and leaves the list. The list, with the playing episode
/// put back on top, survives relaunches through a `MediaCenterStore`.
@MainActor @Observable
public final class MediaQueue {
    /// Plays the current episode; views read its state and drive its seek and skip controls.
    public let player: PodcastPlayer
    /// What plays after the current episode, in order. Never holds the current episode or the same episode twice.
    public private(set) var upNext: [PodcastEpisode]

    private let store: any MediaCenterStore

    /// - Parameters:
    ///   - engine: Plays the audio; inject a silent one in tests and previews.
    ///   - nowPlaying: Shows the episode on the Lock Screen and in Control Center; nil leaves them alone.
    ///   - store: Restores Up Next now and saves every change to it.
    public init(
        engine: any PodcastAudioEngine = AVPodcastAudioEngine(),
        nowPlaying: (any PodcastNowPlaying)? = nil,
        store: any MediaCenterStore = UserDefaultsMediaCenterStore()
    ) {
        let engine = FinishReportingAudioEngine(engine)
        player = PodcastPlayer(engine: engine, nowPlaying: nowPlaying)
        upNext = store.queue
        self.store = store
        engine.onFinish = { [weak self] in self?.playNextInQueue() }
    }

    /// Whether `episode` waits in Up Next.
    public func isQueued(_ episode: PodcastEpisode) -> Bool {
        upNext.contains { $0.id == episode.id }
    }

    /// Plays `episode` now, taking it out of Up Next. Whatever was playing is dropped, not queued.
    public func play(_ episode: PodcastEpisode) {
        upNext.removeAll { $0.id == episode.id }
        player.play(episode)
        save()
    }

    /// Pauses `episode` when it is the one playing or loading, plays it otherwise: what tapping an episode does.
    public func togglePlayPause(_ episode: PodcastEpisode) {
        guard player.isCurrent(episode) else { return play(episode) }
        player.togglePlayPause(episode)
    }

    /// Puts `episode` at the top of Up Next, moving it there if it was further down. The current episode stays put.
    public func playNext(_ episode: PodcastEpisode) {
        enqueue(episode) { $0.insert(episode, at: 0) }
    }

    /// Puts `episode` at the bottom of Up Next, moving it there if it was higher up. The current episode stays put.
    public func playLast(_ episode: PodcastEpisode) {
        enqueue(episode) { $0.append(episode) }
    }

    /// Plays the top of Up Next, or stops when Up Next is empty: the Next button, and what happens at an episode's end.
    public func playNextInQueue() {
        guard let next = upNext.first else {
            player.stop()
            return save()
        }
        play(next)
    }

    /// Reorders Up Next, as `List`'s `onMove` reports it.
    public func move(fromOffsets source: IndexSet, toOffset destination: Int) {
        upNext.move(fromOffsets: source, toOffset: destination)
        save()
    }

    /// Takes these positions out of Up Next, as `List`'s `onDelete` reports them.
    public func remove(atOffsets offsets: IndexSet) {
        upNext.remove(atOffsets: offsets)
        save()
    }

    /// Takes `episode` out of Up Next.
    public func remove(_ episode: PodcastEpisode) {
        upNext.removeAll { $0.id == episode.id }
        save()
    }

    /// Empties Up Next; the current episode keeps playing.
    public func clear() {
        upNext.removeAll()
        save()
    }

    private func enqueue(_ episode: PodcastEpisode, _ insert: (inout [PodcastEpisode]) -> Void) {
        guard !player.isCurrent(episode) else { return }
        upNext.removeAll { $0.id == episode.id }
        insert(&upNext)
        save()
    }

    /// Saves the current episode on top of Up Next, so a relaunch offers it first.
    private func save() {
        store.queue = [player.currentEpisode].compactMap { $0 } + upNext
    }
}
