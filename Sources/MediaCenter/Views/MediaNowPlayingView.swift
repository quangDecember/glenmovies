import Podcast_Player
import Podcast_Shared_UI
import RSS_Shared_Backend
import SwiftUI

/// Now Playing and Up Next on one screen: the playing episode with its controls on top, the queue below.
/// Tap a queued episode to play it now, drag to reorder, swipe to remove; Edit and Clear work on the whole list.
public struct MediaNowPlayingView: View {
    let queue: MediaQueue
    @Environment(\.dismiss) private var dismiss

    /// The screen for `queue`.
    public init(queue: MediaQueue) {
        self.queue = queue
    }

    public var body: some View {
        NavigationStack {
            List {
                if let episode = queue.player.currentEpisode {
                    Section {
                        MediaNowPlayingHeader(episode: episode, queue: queue)
                    }
                }
                if !queue.upNext.isEmpty {
                    Section(L10n.upNext) {
                        ForEach(queue.upNext) { episode in
                            Button {
                                queue.play(episode)
                            } label: {
                                PodcastEpisodeRow(episode: episode)
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("mediaCenter.upNext.episode")
                        }
                        .onMove { queue.move(fromOffsets: $0, toOffset: $1) }
                        .onDelete { queue.remove(atOffsets: $0) }
                    }
                }
            }
            .overlay {
                if queue.player.currentEpisode == nil, queue.upNext.isEmpty {
                    ContentUnavailableView(
                        L10n.queueEmptyTitle,
                        systemImage: "list.bullet",
                        description: Text(L10n.queueEmptyMessage)
                    )
                }
            }
            .navigationTitle(L10n.upNext)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.done) { dismiss() }
                        .accessibilityIdentifier("mediaCenter.nowPlaying.done")
                }
                if !queue.upNext.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        EditButton()
                    }
                    ToolbarItem(placement: .bottomBar) {
                        Button(L10n.clear, role: .destructive, action: queue.clear)
                            .accessibilityIdentifier("mediaCenter.upNext.clear")
                    }
                }
            }
        }
    }
}

/// The playing episode: big artwork, title and show, progress and skips, then play/pause and next.
/// Every button is borderless so each hit-tests on its own inside the list row.
struct MediaNowPlayingHeader: View {
    let episode: PodcastEpisode
    let queue: MediaQueue

    var body: some View {
        VStack(spacing: 16) {
            MediaArtwork(url: episode.artworkURL, size: 220)
                .shadow(radius: 10, y: 4)
            VStack(spacing: 4) {
                Text(episode.title)
                    .font(.title3.weight(.semibold))
                    .multilineTextAlignment(.center)
                Text(episode.podcastTitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            if case .failed = queue.player.state {
                Text(L10n.playbackFailed)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
            PodcastPlayerControls(player: queue.player)
            HStack(spacing: 40) {
                Button {
                    queue.togglePlayPause(episode)
                } label: {
                    MediaPlaybackIcon(mode: .init(episode, on: queue.player), font: .system(size: 56))
                }
                .accessibilityIdentifier("mediaCenter.nowPlaying.playPause")
                Button(action: queue.playNextInQueue) {
                    Image(systemName: "forward.end.fill")
                        .font(.title)
                        .frame(minWidth: 44, minHeight: 44)
                }
                .disabled(queue.upNext.isEmpty)
                .accessibilityLabel(L10n.nextEpisode)
                .accessibilityIdentifier("mediaCenter.nowPlaying.next")
            }
            .buttonStyle(.borderless)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("mediaCenter.nowPlaying")
    }
}

#if DEBUG
#Preview("Playing with Up Next") {
    MediaCenterPreviewCatalog.nowPlaying.view
}

#Preview("Empty") {
    MediaCenterPreviewCatalog.nowPlayingEmpty.view
}
#endif
