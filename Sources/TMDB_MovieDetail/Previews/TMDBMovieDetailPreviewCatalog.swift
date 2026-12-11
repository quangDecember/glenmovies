#if DEBUG
import PlexIntegration
import Podcast_Player
import RSS_Shared_Backend
import SwiftfinLauncher
import SwiftUI
import TMDB_Shared_Backend

/// Every movie detail preview as a view of its own, so Xcode's canvas, the integration launcher
/// and the screenshot run all render the same thing. Everything but `demo` is seeded with the
/// sample movie and never reaches TMDB; `demo` is the live page.
public enum TMDBMovieDetailPreviewCatalog: String, CaseIterable, Identifiable {
    public var id: String {
        rawValue
    }

    case demo
    case detailPage
    case creditSection
    case watchProviders
    case watchProvidersLoading
    case watchProvidersError
    case ostSection
    case jellyfinSection
    case podcastReview
    case podcastReviewLoading
    case podcastReviewError
    case articleReview
    /// IGN's and /Film's reviews in the horizontal carousel.
    case articleReviewTwoSources
    case articleReviewLoading
    case articleReviewError
    case plexSection
    case serverSection
    case serverSectionPlexOnly
    case sectionRetry
    /// A Pokémon movie, so the page shows its "Open Pokédex" link.
    case pokedexLink
    /// Three loaded movies to swipe between, opened on the middle one.
    case pager

    @MainActor @ViewBuilder
    public var view: some View {
        switch self {
        case .demo:
            TMDBMovieDetailDemoView()
        case .detailPage:
            NavigationStack { Self.loadedPage(movie: exampleMovieDetail) }
        case .pokedexLink:
            NavigationStack { Self.loadedPage(movie: Self.pokemonMovie) }
        case .pager:
            NavigationStack {
                MovieDetailPager(
                    movies: [exampleMovieDetail, sampleApeMovie, Self.pokemonMovie],
                    selectedMovieId: sampleApeMovie.id,
                    page: Self.loadedPage(movie:)
                )
            }
        case .creditSection:
            MovieCreditSection(movieId: exampleMovieCredits.id, creditsViewModel: Self.creditsViewModel, personRouteBuilder: { $0 })
        case .watchProviders, .watchProvidersLoading, .watchProvidersError:
            MovieWatchProvidersSection(movieId: exampleMovieDetail.id, watchProvidersViewModel: watchProvidersViewModel)
        case .plexSection:
            List {
                Section {
                    MoviePlexSection(plexViewModel: Self.plexViewModel(), movieTitle: "Dune", movieYear: 2021)
                }
            }
        case .serverSection, .serverSectionPlexOnly:
            // Plain, like the detail page, so the section header looks the same.
            List {
                MovieServerSection(
                    movieTitle: "Dune",
                    movieId: 438_631,
                    movieYear: 2021,
                    jellyfinViewModel: self == .serverSection ? Self.jellyfinViewModel() : Self.signedOutJellyfinViewModel,
                    plexViewModel: Self.plexViewModel()
                )
            }
            .listStyle(.plain)
        case .podcastReview, .podcastReviewLoading, .podcastReviewError:
            List {
                Section {
                    MoviePodcastReviewSection(podcastReviewViewModel: podcastReviewViewModel)
                }
            }
        case .articleReview, .articleReviewTwoSources, .articleReviewLoading, .articleReviewError:
            List {
                Section {
                    MovieArticleReviewSection(articleReviewViewModel: articleReviewViewModel)
                }
            }
        default:
            staticView
        }
    }

    @MainActor @ViewBuilder
    private var staticView: some View {
        switch self {
        case .ostSection:
            List {
                MovieOSTSection(ostViewModel: Self.ostViewModel)
            }
        case .jellyfinSection:
            let viewModel = Self.jellyfinViewModel()
            List {
                Section {
                    MovieJellyfinSection(movieTitle: "Dune", movieId: 438_631, jellyfinViewModel: viewModel)
                }
            }
            .task {
                await viewModel.load(title: "Dune", tmdbID: 438_631)
            }
        default:
            List {
                SectionRetryView(message: "The Internet connection appears to be offline.") {}
            }
        }
    }

    @MainActor
    private var watchProvidersViewModel: MovieWatchProvidersViewModel {
        let viewModel = MovieWatchProvidersViewModel(apiService: PreviewTMDBAPIRequester())
        switch self {
        case .watchProvidersLoading: viewModel.state = .loading
        case .watchProvidersError: viewModel.state = .error("The Internet connection appears to be offline.")
        default: viewModel.state = .success(.example)
        }
        return viewModel
    }

    @MainActor
    private var podcastReviewViewModel: MoviePodcastReviewViewModel {
        switch self {
        case .podcastReviewLoading: Self.podcastReviewViewModel(.loading)
        case .podcastReviewError: Self.podcastReviewViewModel(.error("The Internet connection appears to be offline."))
        default: Self.podcastReviewViewModel(.found(Self.sampleReview))
        }
    }

    @MainActor
    private var articleReviewViewModel: MovieArticleReviewViewModel {
        switch self {
        case .articleReviewLoading: Self.articleReviewViewModel(.loading)
        case .articleReviewError: Self.articleReviewViewModel(.error("The Internet connection appears to be offline."))
        case .articleReviewTwoSources: Self.articleReviewViewModel(.found(Self.sampleArticles))
        default: Self.articleReviewViewModel(.found([Self.sampleArticle]))
        }
    }
}

private extension TMDBMovieDetailPreviewCatalog {
    /// The page with every section already loaded, so it never asks TMDB for anything.
    @MainActor
    static func loadedPage(movie: Movie) -> some View {
        let apiService = PreviewTMDBAPIRequester()
        let movieDetailViewModel = MovieDetailViewModel(apiService: apiService)
        movieDetailViewModel.state = .success(movie)
        let watchProvidersViewModel = MovieWatchProvidersViewModel(apiService: apiService)
        watchProvidersViewModel.state = .success(.example)

        return MovieDetailPage(
            movie: movie,
            // Only used to build view models, and every one is passed in.
            apiService: TMDBAPIService(apiKey: ""),
            movieDetailViewModel: movieDetailViewModel,
            creditsViewModel: creditsViewModel,
            watchProvidersViewModel: watchProvidersViewModel,
            ostViewModel: MovieOSTViewModel(),
            jellyfinViewModel: jellyfinViewModel(title: exampleMovieDetail.userTitle),
            plexViewModel: plexViewModel(title: exampleMovieDetail.userTitle),
            podcastReviewViewModel: podcastReviewViewModel(.found(sampleReview)),
            articleReviewViewModel: articleReviewViewModel(.found(sampleArticles)),
            discoverMovieByKeywordRouteBuilder: { _ in 1 },
            photoSlidesRouteBuilder: { _, index in index },
            pokedexRouteBuilder: { 2 }
        )
    }

    /// Matched by `PokemonMovieMatcher` through both its title and the "pocket monsters" keyword.
    static var pokemonMovie: Movie {
        Movie(
            id: 447_404,
            originalTitle: "Pokémon Detective Pikachu",
            title: "Pokémon Detective Pikachu",
            overview: "In a world where people collect pocket-size monsters to do battle, a boy teams up with a talking Pikachu to find his missing father.",
            posterPath: "/uhWvnFgg3BNlcUz0Re1HfQqIcCD.jpg",
            backdropPath: nil,
            popularity: 40.2,
            voteAverage: 6.9,
            voteCount: 5800,
            releaseDate: "2019-05-03",
            genres: [Genre(id: 28, name: "Action"), Genre(id: 10751, name: "Family")],
            runtime: 104,
            status: "Released",
            video: false,
            keywords: Movie.Keywords(keywords: [Keyword(id: 11_551, name: "pocket monsters")])
        )
    }

    @MainActor
    static var creditsViewModel: MovieCastingViewModel {
        let viewModel = MovieCastingViewModel(apiService: PreviewTMDBAPIRequester())
        viewModel.state = .success(exampleMovieCredits)
        return viewModel
    }

    @MainActor
    static var ostViewModel: MovieOSTViewModel {
        let viewModel = MovieOSTViewModel()
        viewModel.state = .success([
            MovieOSTAlbumDisplayModel(
                id: "1",
                title: "Superman (Original Motion Picture Soundtrack)",
                artistName: "Various Artists",
                trackCount: 24,
                artwork: nil,
                url: URL(string: "https://music.apple.com")
            ),
        ])
        return viewModel
    }

    @MainActor
    static func jellyfinViewModel(title: String = "Dune (2021)") -> MovieJellyfinViewModel {
        let match = JellyfinMovieMatch(
            id: "abc",
            title: title,
            runtimeSeconds: 9315,
            playedFraction: 0.35,
            resumeSeconds: 3260,
            isPlayed: false
        )
        let viewModel = MovieJellyfinViewModel(service: PreviewJellyfinLibraryService(match: match))
        viewModel.state = .found(match)
        return viewModel
    }

    @MainActor
    static var signedOutJellyfinViewModel: MovieJellyfinViewModel {
        let viewModel = MovieJellyfinViewModel(service: PreviewJellyfinLibraryService(match: nil))
        viewModel.state = .unavailable
        return viewModel
    }

    /// A match built here has no server behind it, so its player shows why it cannot play.
    @MainActor
    static func plexViewModel(title: String = "Dune") -> MoviePlexViewModel {
        let match = PlexMovieMatch(
            id: "42",
            title: title,
            runtimeSeconds: 9315,
            playedFraction: 0.6,
            resumeSeconds: 5589,
            isPlayed: false
        )
        let viewModel = MoviePlexViewModel(service: PreviewPlexLibraryService(match: match))
        viewModel.state = .found(match)
        return viewModel
    }

    /// A review section in `state`, its silent player paused two minutes into the sample review.
    @MainActor
    static func podcastReviewViewModel(_ state: MoviePodcastReviewState) -> MoviePodcastReviewViewModel {
        let viewModel = MoviePodcastReviewViewModel(
            feedProvider: PreviewRSSFeedProvider(),
            player: .preview(.paused, episode: sampleReview, elapsed: 125)
        )
        viewModel.state = state
        return viewModel
    }

    /// IGN's feed as previews see it: one review, of the sample movie, so the page finds it without downloading.
    static let sampleReviewFeed = RSSFeed(
        title: "IGN Movie Reviews",
        items: [
            RSSItem(
                guid: "preview-paddington-in-peru",
                title: "Paddington in Peru Review",
                summary: "IGN's review of Paddington in Peru.",
                publishedAt: Date(timeIntervalSince1970: 1_731_024_000),
                duration: 512,
                enclosure: RSSEnclosure(url: URL(fileURLWithPath: "/dev/null"))
            ),
        ]
    )

    static var sampleReview: PodcastEpisode {
        sampleReviewFeed.episodes[0]
    }

    /// A written review section in `state`.
    @MainActor
    static func articleReviewViewModel(_ state: MovieArticleReviewState) -> MovieArticleReviewViewModel {
        let viewModel = MovieArticleReviewViewModel(feedProvider: PreviewRSSFeedProvider())
        viewModel.state = state
        return viewModel
    }

    /// IGN's written reviews feed as previews see it: one review, of the sample movie, so the page finds it
    /// without downloading.
    static let sampleArticleFeed = RSSFeed(
        title: "IGN Reviews",
        items: [
            RSSItem(
                guid: "preview-paddington-in-peru-article",
                title: "Paddington in Peru Review",
                link: URL(string: "https://www.ign.com/articles/paddington-in-peru-review"),
                author: "IGN",
                description: "IGN's written review of Paddington in Peru.",
                publishedAt: Date(timeIntervalSince1970: 1_731_024_000)
            ),
        ]
    )

    /// /Film's feed as previews see it, titled the way /Film titles its reviews.
    static let sampleSlashFilmArticleFeed = RSSFeed(
        title: "/Film",
        items: [
            RSSItem(
                guid: "preview-paddington-in-peru-slashfilm",
                title: "Paddington in Peru Review: The Sample Verdict Goes Here",
                link: URL(string: "https://www.slashfilm.com/paddington-in-peru-review/"),
                author: "/Film",
                description: "/Film's written review of Paddington in Peru.",
                publishedAt: Date(timeIntervalSince1970: 1_731_024_000)
            ),
        ]
    )

    static var sampleArticle: ReviewArticle {
        sampleArticleFeed.articles[0]
    }

    /// IGN's and /Film's sample reviews, in the order the page shows them.
    static var sampleArticles: [ReviewArticle] {
        [sampleArticle, sampleSlashFilmArticleFeed.articles[0]]
    }

    static var sampleKeywords: [Keyword] {
        [
            Keyword(id: 613, name: "new year's eve"),
            Keyword(id: 592, name: "capitalism"),
            Keyword(id: 2449, name: "black market"),
            Keyword(id: 1284, name: "identity"),
            Keyword(id: 10123, name: "dark comedy"),
            Keyword(id: 8201, name: "satire"),
            Keyword(id: 4995, name: "aging"),
            Keyword(id: 6562, name: "celebrity"),
            Keyword(id: 11322, name: "female protagonist"),
            Keyword(id: 12670, name: "los angeles, california"),
            Keyword(id: 163_405, name: "aerobics"),
            Keyword(id: 170_383, name: "disfigurement"),
            Keyword(id: 187_056, name: "woman director"),
            Keyword(id: 214_664, name: "beauty standards"),
            Keyword(id: 224_636, name: "horror comedy"),
            Keyword(id: 228_429, name: "insecure woman"),
            Keyword(id: 245_415, name: "toxic masculinity"),
            Keyword(id: 251_961, name: "drug"),
            Keyword(id: 283_085, name: "body horror"),
            Keyword(id: 295_902, name: "actress"),
            Keyword(id: 325_778, name: "bold"),
            Keyword(id: 325_801, name: "distressing"),
        ]
    }
}

/// Answers with the sample feeds, so previews never reach IGN.
private struct PreviewRSSFeedProvider: RSSFeedProviding {
    func feed(at url: URL) async throws -> RSSFeed {
        [ReviewFeed.ign: TMDBMovieDetailPreviewCatalog.sampleArticleFeed, ReviewFeed.slashFilm: TMDBMovieDetailPreviewCatalog.sampleSlashFilmArticleFeed][url]
            ?? TMDBMovieDetailPreviewCatalog.sampleReviewFeed
    }
}

private struct PreviewJellyfinLibraryService: JellyfinLibraryServicing {
    let match: JellyfinMovieMatch?
    var isAvailable: Bool { true }

    func findMovie(title: String, tmdbID: Int) async throws -> JellyfinMovieMatch? {
        match
    }
}

private struct PreviewPlexLibraryService: PlexLibraryServicing {
    let match: PlexMovieMatch
    var isSignedIn: Bool { true }

    func findMovie(title: String, year: Int?) async throws -> PlexMovieMatch? {
        match
    }
}
#endif
