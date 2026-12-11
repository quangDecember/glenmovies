import Combine
import Foundation
import RSS_Shared_Backend

public enum MovieArticleReviewState: Equatable {
    case loading
    case found(ReviewArticle)
    case notFound
    case error(String)
}

/// Finds the movie's written review in IGN's reviews feed.
@MainActor
public final class MovieArticleReviewViewModel: ObservableObject {
    @Published var state: MovieArticleReviewState = .loading

    /// The feed only holds the newest reviews, so most movies have none, and then the page leaves the section out.
    var isVisible: Bool {
        state != .notFound
    }

    private let feedProvider: any RSSFeedProviding
    private let feedURL: URL
    private var loadedMovie: (title: String, releaseDate: Date?)?

    /// - Parameters:
    ///   - feedProvider: Downloads the feed; the shared service caches it, so every movie page reuses one download.
    ///   - feedURL: The written reviews RSS feed.
    public init(feedProvider: any RSSFeedProviding = RSSFeedService.shared, feedURL: URL = ReviewFeed.ign) {
        self.feedProvider = feedProvider
        self.feedURL = feedURL
    }

    /// Looks for the review of `title` once; `releaseDate` picks between remakes that share a title.
    func load(title: String, releaseDate: Date?) async {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty, loadedMovie?.title != trimmedTitle else { return }

        loadedMovie = (trimmedTitle, releaseDate)
        await search()
    }

    /// Searches the last loaded title again, after a failure.
    func reload() async {
        guard state != .loading else { return }
        await search()
    }

    private func search() async {
        guard let movie = loadedMovie else { return }
        state = .loading

        do {
            let articles = try await feedProvider.feed(at: feedURL).articles
            state = PodcastReviewMatcher.review(of: movie.title, releasedOn: movie.releaseDate, in: articles)
                .map(MovieArticleReviewState.found) ?? .notFound
        } catch {
            // Leaving the page cancels the download. Forget the title so re-entering searches again
            // instead of showing a cancellation as a failure.
            guard !Task.isCancelled else {
                loadedMovie = nil
                return
            }
            state = .error(error.localizedDescription)
        }
    }
}
