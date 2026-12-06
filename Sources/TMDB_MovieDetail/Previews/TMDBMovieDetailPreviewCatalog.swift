#if DEBUG
import PlexIntegration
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
