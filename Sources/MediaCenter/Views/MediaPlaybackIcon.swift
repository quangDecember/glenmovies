import Podcast_Player
import RSS_Shared_Backend
import SwiftUI

/// Play, pause, or a spinner while loading, for one episode: the label of a button that toggles it.
struct MediaPlaybackIcon: View {
    let mode: Mode
    var font = Font.title

    var body: some View {
        Group {
            if let systemImage = mode.systemImage {
                Image(systemName: systemImage)
                    .font(font)
            } else {
                ProgressView()
            }
        }
        .frame(minWidth: 44, minHeight: 44)
        .accessibilityLabel(mode.accessibilityLabel)
    }

    /// What the icon shows for an episode, given the player's state.
    enum Mode: Equatable {
        case play
        case pause
        case loading

        /// Anything but the current, playing or loading episode offers to play.
        init(isCurrent: Bool, state: PodcastPlaybackState) {
            switch (isCurrent, state) {
            case (true, .loading): self = .loading
            case (true, .playing): self = .pause
            default: self = .play
            }
        }

        /// The mode for `episode` on `player`.
        @MainActor init(_ episode: PodcastEpisode, on player: PodcastPlayer) {
            self.init(isCurrent: player.isCurrent(episode), state: player.state)
        }

        /// The SF Symbol, or nil for a spinner.
        var systemImage: String? {
            switch self {
            case .play: "play.circle.fill"
            case .pause: "pause.circle.fill"
            case .loading: nil
            }
        }

        var accessibilityLabel: String {
            switch self {
            case .play: L10n.play
            case .pause: L10n.pause
            case .loading: L10n.loading
            }
        }
    }
}

#if DEBUG
#Preview {
    MediaCenterPreviewCatalog.playbackIcons.view
}
#endif
