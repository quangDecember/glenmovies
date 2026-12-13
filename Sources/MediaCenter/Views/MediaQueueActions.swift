import RSS_Shared_Backend
import SwiftUI

/// Play Next and Play Last as leading swipe actions and as a context menu, plus Remove from Up Next once queued:
/// how Apple Podcasts queues an episode from any list.
struct MediaQueueActions: ViewModifier {
    let episode: PodcastEpisode
    let queue: MediaQueue

    func body(content: Content) -> some View {
        content
            .swipeActions(edge: .leading) {
                playNextButton.tint(.orange)
                playLastButton.tint(.indigo)
            }
            .contextMenu {
                playNextButton
                playLastButton
                if queue.isQueued(episode) {
                    Button(L10n.removeFromUpNext, systemImage: "minus.circle", role: .destructive) {
                        queue.remove(episode)
                    }
                }
            }
    }

    private var playNextButton: some View {
        Button(L10n.playNext, systemImage: "text.line.first.and.arrowtriangle.forward") {
            queue.playNext(episode)
        }
        .accessibilityIdentifier("mediaCenter.playNext")
    }

    private var playLastButton: some View {
        Button(L10n.playLast, systemImage: "text.line.last.and.arrowtriangle.forward") {
            queue.playLast(episode)
        }
        .accessibilityIdentifier("mediaCenter.playLast")
    }
}

extension View {
    /// Adds Play Next, Play Last and Remove from Up Next for `episode` on `queue`.
    func mediaQueueActions(for episode: PodcastEpisode, queue: MediaQueue) -> some View {
        modifier(MediaQueueActions(episode: episode, queue: queue))
    }
}
