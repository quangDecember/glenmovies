import Combine
import Foundation
import RSS_Shared_Backend

public enum MovieArticleReviewState: Equatable {
    case loading
    /// One review per feed that has one, in feed order; never empty.
    case found([ReviewArticle])
    case notFound
    case error(String)
}

/// Finds the movie's written reviews in IGN's and /Film's review feeds.
@MainActor
public final class MovieArticleReviewViewModel: ObservableObject {
    @Published var state: MovieArticleReviewState = .loading

    /// The feeds only hold the newest reviews, so most movies have none, and then the page leaves the section out.
    var isVisible: Bool {
        state != .notFound
    }

    private let feedProvider: any RSSFeedProviding
    private let feedURLs: [URL]
    private var loadedMovie: (title: String, releaseDate: Date?)?

    /// - Parameters:
    ///   - feedProvider: Downloads the feeds; the shared service caches them, so every movie page reuses one download each.
    ///   - feedURLs: The written review RSS feeds, in the order their reviews are shown.
    public init(feedProvider: any RSSFeedProviding = RSSFeedService.shared, feedURLs: [URL] = ReviewFeed.all) {
        self.feedProvider = feedProvider
        self.feedURLs = feedURLs
    }

    /// Looks for the reviews of `title` once; `releaseDate` picks between remakes that share a title.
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

    /// Asks every feed at once. A review from any feed is shown even when another failed; the failure is only
    /// surfaced, with a retry, when no feed had a review.
    private func search() async {
        guard let movie = loadedMovie else { return }
        state = .loading

        let results = await withTaskGroup(of: (Int, Result<ReviewArticle?, any Error>).self) { [feedProvider] group in
            for (index, url) in feedURLs.enumerated() {
                group.addTask {
                    do {
                        let articles = try await feedProvider.feed(at: url).articles
                        return (index, .success(PodcastReviewMatcher.review(of: movie.title, releasedOn: movie.releaseDate, in: articles)))
                    } catch {
                        return (index, .failure(error))
                    }
                }
            }
            var results: [Int: Result<ReviewArticle?, any Error>] = [:]
            for await (index, result) in group {
                results[index] = result
            }
            return results
        }

        // Leaving the page cancels the downloads. Forget the title so re-entering searches again
        // instead of showing a cancellation as a failure.
        guard !Task.isCancelled else {
            loadedMovie = nil
            return
        }

        let ordered = feedURLs.indices.compactMap { results[$0] }
        let articles = ordered.compactMap { try? $0.get() }
        if !articles.isEmpty {
            state = .found(articles)
        } else if let failure = ordered.lazy.compactMap(\.failure).first {
            state = .error(failure.localizedDescription)
        } else {
            state = .notFound
        }
    }
}

private extension Result {
    var failure: Failure? {
        if case let .failure(error) = self { error } else { nil }
    }
}
