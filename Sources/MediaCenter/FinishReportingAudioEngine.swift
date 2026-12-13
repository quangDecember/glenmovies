import Foundation
import Podcast_Player

/// Passes everything through to another engine, and calls `onFinish` once the player has handled an episode's end,
/// so the queue can start the next one without `PodcastPlayer` knowing about queues.
@MainActor
final class FinishReportingAudioEngine: PodcastAudioEngine {
    var onEvent: (@MainActor (PodcastAudioEvent) -> Void)?
    /// Runs after `onEvent` has received `.finished`.
    var onFinish: (@MainActor () -> Void)?

    private let base: any PodcastAudioEngine

    /// Wraps `base`, taking over its `onEvent`.
    init(_ base: any PodcastAudioEngine) {
        self.base = base
        base.onEvent = { [weak self] event in
            self?.onEvent?(event)
            if event == .finished { self?.onFinish?() }
        }
    }

    func load(_ url: URL) { base.load(url) }
    func play() { base.play() }
    func pause() { base.pause() }
    func seek(to time: TimeInterval) { base.seek(to: time) }
    func stop() { base.stop() }
}
