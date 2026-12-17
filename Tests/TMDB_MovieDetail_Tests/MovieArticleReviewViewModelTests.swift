import Foundation
import RSS_Shared_Backend
@testable import TMDB_MovieDetail
import XCTest

@MainActor
final class MovieArticleReviewViewModelTests: XCTestCase {
    // MARK: One feed

    func testLoadFindsTheExactReviewInTheIGNFeed() async {
        let provider = StubRSSFeedProvider(result: .success(.articlesStub()))
        let viewModel = makeViewModel(provider)

        await viewModel.load(title: "  Superman  ", releaseDate: nil)

        XCTAssertEqual(provider.requestedURLs, [ReviewFeed.ign])
        XCTAssertEqual(viewModel.state.articles?.map(\.title), ["Superman Review"])
        XCTAssertTrue(viewModel.isVisible)
    }

    func testLoadHidesTheSectionWhenIGNNeverReviewedTheMovie() async {
        let viewModel = makeViewModel(StubRSSFeedProvider(result: .success(.articlesStub())))

        await viewModel.load(title: "Dune", releaseDate: nil)

        XCTAssertEqual(viewModel.state, .notFound)
        XCTAssertFalse(viewModel.isVisible)
    }

    func testLoadIgnoresItemsWithoutALink() async {
        // The podcast stub's items have enclosures but no links, so none of them is an article.
        let viewModel = makeViewModel(StubRSSFeedProvider(result: .success(.stub())))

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
        let viewModel = makeViewModel(provider)

        await viewModel.load(title: "Silent Night", releaseDate: original)

        XCTAssertEqual(viewModel.state.articles?.map(\.id), ["2021"])
    }

    func testLoadSurfacesAFailureAndReloadRetriesIt() async {
        let provider = StubRSSFeedProvider(result: .failure(StubError()))
        let viewModel = makeViewModel(provider)

        await viewModel.load(title: "Superman", releaseDate: nil)
        XCTAssertEqual(viewModel.state, .error("stub failure"))
        XCTAssertTrue(viewModel.isVisible)

        provider.result = .success(.articlesStub())
        await viewModel.reload()

        XCTAssertEqual(viewModel.state.articles?.map(\.title), ["Superman Review"])
        XCTAssertEqual(provider.requestedURLs.count, 2)
    }

    func testLoadSkipsARepeatOfTheSameTitleAndSearchesANewOne() async {
        let provider = StubRSSFeedProvider(result: .success(.articlesStub()))
        let viewModel = makeViewModel(provider)

        await viewModel.load(title: "Superman", releaseDate: nil)
        await viewModel.load(title: "Superman", releaseDate: nil)
        XCTAssertEqual(provider.requestedURLs.count, 1)

        await viewModel.load(title: "Clayface", releaseDate: nil)
        XCTAssertEqual(provider.requestedURLs.count, 2)
        XCTAssertEqual(viewModel.state.articles?.map(\.title), ["Clayface Review"])
    }

    func testLoadIgnoresBlankTitles() async {
        let provider = StubRSSFeedProvider(result: .success(.articlesStub()))
        let viewModel = makeViewModel(provider)

        await viewModel.load(title: "   ", releaseDate: nil)

        XCTAssertTrue(provider.requestedURLs.isEmpty)
        XCTAssertEqual(viewModel.state, .loading)
    }

    func testCancelledLoadForgetsTheTitleSoReEnteringSearchesAgain() async {
        let provider = StubRSSFeedProvider(result: .success(.articlesStub()))
        let viewModel = makeViewModel(provider)

        let leftPage = Task { await viewModel.load(title: "Superman", releaseDate: nil) }
        leftPage.cancel()
        await leftPage.value
        XCTAssertEqual(viewModel.state, .loading)

        await viewModel.load(title: "Superman", releaseDate: nil)

        XCTAssertEqual(provider.requestedURLs.count, 2)
        XCTAssertEqual(viewModel.state.articles?.map(\.title), ["Superman Review"])
    }

    // MARK: IGN and /Film

    func testLoadAsksEveryFeedAndKeepsTheirOrder() async {
        let provider = twoSourceProvider()
        let viewModel = MovieArticleReviewViewModel(feedProvider: provider)

        await viewModel.load(title: "Superman", releaseDate: nil)

        XCTAssertEqual(Set(provider.requestedURLs), [ReviewFeed.ign, ReviewFeed.slashFilm])
        XCTAssertEqual(viewModel.state.articles?.map(\.site), ["ign.com", "slashfilm.com"])
        XCTAssertEqual(viewModel.state.articles?.map(\.title), ["Superman Review", "Superman Review: A Sample Verdict"])
    }

    func testLoadShowsTheOneSiteThatReviewedTheMovie() async {
        let viewModel = MovieArticleReviewViewModel(feedProvider: twoSourceProvider())

        await viewModel.load(title: "Dune: Part Three", releaseDate: nil)

        XCTAssertEqual(viewModel.state.articles?.map(\.site), ["slashfilm.com"])
    }

    func testLoadHidesTheSectionWhenNoSiteReviewedTheMovie() async {
        let viewModel = MovieArticleReviewViewModel(feedProvider: twoSourceProvider())

        await viewModel.load(title: "Dune", releaseDate: nil)

        XCTAssertEqual(viewModel.state, .notFound)
        XCTAssertFalse(viewModel.isVisible)
    }

    func testAReviewFromOneSiteHidesTheOthersFailure() async {
        let provider = twoSourceProvider(ign: .failure(StubError()))
        let viewModel = MovieArticleReviewViewModel(feedProvider: provider)

        await viewModel.load(title: "Superman", releaseDate: nil)

        XCTAssertEqual(viewModel.state.articles?.map(\.site), ["slashfilm.com"])
    }

    func testAFailureWithNoReviewElsewhereShowsTheErrorAndReloadAsksEveryFeedAgain() async {
        let provider = twoSourceProvider(ign: .failure(StubError()))
        let viewModel = MovieArticleReviewViewModel(feedProvider: provider)

        await viewModel.load(title: "Clayface", releaseDate: nil)
        XCTAssertEqual(viewModel.state, .error("stub failure"))
        XCTAssertTrue(viewModel.isVisible)

        provider.results[ReviewFeed.ign] = .success(.articlesStub())
        await viewModel.reload()

        XCTAssertEqual(viewModel.state.articles?.map(\.title), ["Clayface Review"])
        XCTAssertEqual(provider.requestedURLs.count, 4)
    }

    // MARK: Card

    func testCardDetailsJoinSiteAndCritic() {
        let article = ReviewArticle(id: "1", title: "Superman Review", link: URL(string: "https://www.ign.com/a")!, author: "Critic")

        XCTAssertEqual(MovieArticleReviewCard(article: article).details, "ign.com · Critic")
        XCTAssertNil(MovieArticleReviewCard(article: ReviewArticle(id: "2", title: "A", link: URL(string: "about:blank")!)).details)
    }

    // MARK: Helpers

    /// A view model that only reads IGN's feed.
    private func makeViewModel(_ provider: StubRSSFeedProvider) -> MovieArticleReviewViewModel {
        MovieArticleReviewViewModel(feedProvider: provider, feedURLs: [ReviewFeed.ign])
    }

    /// IGN reviewed "Clayface" and "Superman"; /Film reviewed "Superman" and "Dune: Part Three".
    private func twoSourceProvider(ign: Result<RSSFeed, Error> = .success(.articlesStub())) -> StubRSSFeedProvider {
        StubRSSFeedProvider(results: [ReviewFeed.ign: ign, ReviewFeed.slashFilm: .success(.slashFilmStub())])
    }
}

private extension MovieArticleReviewState {
    var articles: [ReviewArticle]? { if case let .found(articles) = self { return articles }; return nil }
}
