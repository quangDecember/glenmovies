import Podcast_Shared_UI
import RSS_Shared_Backend
import SwiftUI

/// An episode in a show's list: tap to play or pause, swipe right or touch and hold to queue it.
/// A queued episode shows the Up Next mark.
public struct MediaEpisodeRow: View {
    let episode: PodcastEpisode
    let queue: MediaQueue

    /// A row for `episode`, played and queued on `queue`.
    public init(episode: PodcastEpisode, queue: MediaQueue) {
        self.episode = episode
        self.queue = queue
    }

    public var body: some View {
        let isQueued = queue.isQueued(episode)
        Button {
            queue.togglePlayPause(episode)
        } label: {
            HStack(spacing: 8) {
                PodcastEpisodeRow(episode: episode)
                VStack(spacing: 4) {
                    MediaPlaybackIcon(mode: .init(episode, on: queue.player))
                        .foregroundStyle(.tint)
                    if isQueued {
                        Image(systemName: "list.bullet")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .accessibilityLabel(L10n.queued)
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityValue(isQueued ? L10n.queued : "")
        .accessibilityIdentifier("mediaCenter.episode")
        .mediaQueueActions(for: episode, queue: queue)
    }
}

#if DEBUG
#Preview {
    MediaCenterPreviewCatalog.episodeRows.view
}
#endif
