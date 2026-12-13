import MediaCenter
import Podcast_Player
import RSS_Shared_Backend
import SwiftUI

@main
struct MediaCenterDemoApp: App {
    @State private var library: MediaLibrary
    @State private var queue: MediaQueue

    init() {
        #if DEBUG
        if DemoFixtures.isEnabled {
            let store = InMemoryMediaCenterStore()
            _library = State(initialValue: MediaLibrary(feedProvider: FixtureRSSFeedProvider(), store: store))
            _queue = State(initialValue: MediaQueue(engine: PodcastSilentAudioEngine(), store: store))
            return
        }
        #endif
        _library = State(initialValue: MediaLibrary())
        // The Info.plist's audio background mode keeps playback going on the Lock Screen.
        _queue = State(initialValue: MediaQueue(nowPlaying: MPPodcastNowPlaying()))
    }

    var body: some Scene {
        WindowGroup {
            DemoTabs(library: library, queue: queue)
        }
    }
}

/// Media Center, and in debug builds every Media Center preview.
struct DemoTabs: View {
    let library: MediaLibrary
    let queue: MediaQueue

    var body: some View {
        TabView {
            Tab(String(localized: .mediaCenterTitle), systemImage: "play.square.stack") {
                MediaCenterView(library: library, queue: queue)
            }
            #if DEBUG
            Tab(String(localized: .componentsTitle), systemImage: "square.grid.2x2") {
                NavigationStack {
                    MediaCenterCatalogView()
                }
            }
            #endif
        }
    }
}

#if DEBUG
#Preview {
    DemoTabs(library: .preview(), queue: .preview(.playing, upNext: Array(PodcastEpisode.previews.dropFirst())))
}
#endif
