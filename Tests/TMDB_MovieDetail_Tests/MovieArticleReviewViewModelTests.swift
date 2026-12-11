import Foundation
import RSS_Shared_Backend
@testable import TMDB_MovieDetail
import XCTest

@MainActor
final class MovieArticleReviewViewModelTests: XCTestCase {
    func testLoadFindsTheExactReviewInTheIGNFeed() async {
        let provider = StubRSSFeedProvider(result: .success(.articlesStub()))
        let viewModel = MovieArticleReviewViewModel(feedProvider: provider)

        await viewModel.load(title: "  Superman  ", releaseDate: nil)

        XCTAssertEqual(provider.requestedURLs, [ReviewFeed.ign])
        XCTAssertEqual(viewModel.state.article?.title, "Superman Review")
        XCTAssertTrue(viewModel.isVisible)
    }

    func testLoadHidesTheSectionWhenIGNNeverReviewedTheMovie() async {
        let viewModel = MovieArticleReviewViewModel(feedProvider: StubRSSFeedProvider(result: .success(.articlesStub())))

        await viewModel.load(title: "Dune", releaseDate: nil)

        XCTAssertEqual(viewModel.state, .notFound)
        XCTAssertFalse(viewModel.isVisible)
    }

    func testLoadIgnoresItemsWithoutALink() async {
        // The podcast stub's items have enclosures but no links, so none of them is an article.
        let viewModel = MovieArticleReviewViewModel(feedProvider: StubRSSFeedProvider(result: .success(.stub())))

        await viewModel.load(title: "Superman", releaseDate: nil)

        XCTAssertEqual(viewModel.state, .notFound)
    }

    func testLoadPicksTheReviewPublishedClosestToTheReleaseDate() async {
        let remake = Date(timeIntervalSince1970: 1_701_000_000) // November 2023
        let original = Date(timeIntervalSince1970: 1_634_000_000) // October 2021
        let link = URL(string: "https://www.ign.com/articles/silent-night-review")
        let provider = StubRSSFeedProvider(result: .success(RSSFeed(title: "IGN Reviews", items: [
            .stub(title: "Silent Night Review", guid: "2023", link: link, publishedAt: remake),
            .stub(title: "Silent Night Review", guid: "2021", link: link, publishedAt: original),
        ])))
        let viewModel = MovieArticleReviewViewModel(feedProvider: provider)

        await viewModel.load(title: "Silent Night", releaseDate: original)

        XCTAssertEqual(viewModel.state.article?.id, "2021")
    }

    func testLoadSurfacesAFailureAndReloadRetriesIt() async {
        let provider = StubRSSFeedProvider(result: .failure(StubError()))
        let viewModel = MovieArticleReviewViewModel(feedProvider: provider)

        await viewModel.load(title: "Superman", releaseDate: nil)
        XCTAssertEqual(viewModel.state, .error("stub failure"))
        XCTAssertTrue(viewModel.isVisible)

        provider.result = .success(.articlesStub())
        await viewModel.reload()

        XCTAssertEqual(viewModel.state.article?.title, "Superman Review")
        XCTAssertEqual(provider.requestedURLs.count, 2)
    }

    func testLoadSkipsARepeatOfTheSameTitleAndSearchesANewOne() async {
        let provider = StubRSSFeedProvider(result: .success(.articlesStub()))
        let viewModel = MovieArticleReviewViewModel(feedProvider: provider)

        await viewModel.load(title: "Superman", releaseDate: nil)
        await viewModel.load(title: "Superman", releaseDate: nil)
        XCTAssertEqual(provider.requestedURLs.count, 1)

        await viewModel.load(title: "Clayface", releaseDate: nil)
        XCTAssertEqual(provider.requestedURLs.count, 2)
        XCTAssertEqual(viewModel.state.article?.title, "Clayface Review")
    }

    func testLoadIgnoresBlankTitles() async {
        let provider = StubRSSFeedProvider(result: .success(.articlesStub()))
        let viewModel = MovieArticleReviewViewModel(feedProvider: provider)

        await viewModel.load(title: "   ", releaseDate: nil)

        XCTAssertTrue(provider.requestedURLs.isEmpty)
        XCTAssertEqual(viewModel.state, .loading)
    }

    func testCancelledLoadForgetsTheTitleSoReEnteringSearchesAgain() async {
        let provider = StubRSSFeedProvider(result: .success(.articlesStub()))
        let viewModel = MovieArticleReviewViewModel(feedProvider: provider)

        let leftPage = Task { await viewModel.load(title: "Superman", releaseDate: nil) }
        leftPage.cancel()
        await leftPage.value
        XCTAssertEqual(viewModel.state, .loading)

        await viewModel.load(title: "Superman", releaseDate: nil)

        XCTAssertEqual(provider.requestedURLs.count, 2)
        XCTAssertEqual(viewModel.state.article?.title, "Superman Review")
    }

    func testCardDetailsJoinSiteAndCritic() {
        let article = ReviewArticle(id: "1", title: "Superman Review", link: URL(string: "https://www.ign.com/a")!, author: "Critic")

        XCTAssertEqual(MovieArticleReviewCard(article: article).details, "ign.com · Critic")
        XCTAssertNil(MovieArticleReviewCard(article: ReviewArticle(id: "2", title: "A", link: URL(string: "about:blank")!)).details)
    }
}

private extension MovieArticleReviewState {
    var article: ReviewArticle? { if case let .found(article) = self { return article }; return nil }
}
