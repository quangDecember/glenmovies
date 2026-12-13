import Podcast_Player
import RSS_Shared_Backend
import SwiftUI

/// The bar above the tab bar: the playing episode, or the top of Up Next when nothing plays, with play/pause and
/// next. Tapping it opens Now Playing. Hidden while there is nothing to play.
public struct MediaMiniPlayer: View {
    let queue: MediaQueue
    let openNowPlaying: () -> Void

    /// A bar for `queue`; `openNowPlaying` runs when it is tapped.
    public init(queue: MediaQueue, openNowPlaying: @escaping () -> Void) {
        self.queue = queue
        self.openNowPlaying = openNowPlaying
    }

    public var body: some View {
        let current = queue.player.currentEpisode
        if let episode = current ?? queue.upNext.first {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Button(action: openNowPlaying) {
                        HStack(spacing: 12) {
                            MediaArtwork(url: episode.artworkURL, size: 44)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(episode.title)
                                    .font(.subheadline.weight(.semibold))
                                    .lineLimit(1)
                                Text(current == nil ? L10n.upNext : episode.podcastTitle)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .contentShape(Rectangle())
                    }
                    .accessibilityHint(L10n.nowPlaying)
                    .accessibilityIdentifier("mediaCenter.miniPlayer.open")

                    Button {
                        queue.togglePlayPause(episode)
                    } label: {
                        MediaPlaybackIcon(mode: .init(episode, on: queue.player), font: .title2)
                    }
                    .accessibilityIdentifier("mediaCenter.miniPlayer.playPause")

                    if current != nil, !queue.upNext.isEmpty {
                        Button(action: queue.playNextInQueue) {
                            Image(systemName: "forward.fill")
                                .font(.title3)
                                .frame(minWidth: 44, minHeight: 44)
                        }
                        .accessibilityLabel(L10n.nextEpisode)
                        .accessibilityIdentifier("mediaCenter.miniPlayer.next")
                    }
                }
                .buttonStyle(.plain)
                .padding(.horizontal)
                .padding(.vertical, 8)

                if current != nil {
                    MediaProgressBar(player: queue.player)
                }
            }
            .background(.bar)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(0.15), radius: 8, y: 2)
            .padding(.horizontal, 8)
            .padding(.bottom, 4)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("mediaCenter.miniPlayer")
        }
    }
}

/// A hairline of played progress. Its own view, so the playhead's half-second ticks redraw only this.
struct MediaProgressBar: View {
    let player: PodcastPlayer

    var body: some View {
        ProgressView(value: player.progress)
            .progressViewStyle(.linear)
            .scaleEffect(y: 0.5)
            .accessibilityHidden(true)
    }
}

/// An episode's artwork in a rounded square, a mic while it loads or when there is none.
struct MediaArtwork: View {
    let url: URL?
    let size: CGFloat

    var body: some View {
        AsyncImage(url: url) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            Color.secondary.opacity(0.2)
                .overlay {
                    Image(systemName: "mic.fill")
                        .foregroundStyle(.secondary)
                }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size / 6))
        .accessibilityHidden(true)
    }
}

#if DEBUG
#Preview("Playing") {
    MediaCenterPreviewCatalog.miniPlayerPlaying.view
}

#Preview("Queued, nothing playing") {
    MediaCenterPreviewCatalog.miniPlayerQueued.view
}
#endif
