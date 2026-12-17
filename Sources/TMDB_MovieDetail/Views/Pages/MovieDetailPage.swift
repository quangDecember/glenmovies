import PhotoListViewer
import SwiftUI
import TMDB_Shared_Backend
import TMDB_Shared_UI

@available(iOS 16.0, *)
public struct MovieDetailPage<Route: Hashable>: View {
    var movie: Movie
    // Owned by the page: an @ObservedObject created in `init` is thrown away on every parent
    // redraw, which would reset each view model to `.initial` without `.task` running again.
    @StateObject var movieDetailViewModel: MovieDetailViewModel
    @StateObject var creditsViewModel: MovieCastingViewModel
    @StateObject var watchProvidersViewModel: MovieWatchProvidersViewModel
    @StateObject var ostViewModel: MovieOSTViewModel
    @StateObject var jellyfinViewModel: MovieJellyfinViewModel
    @StateObject var plexViewModel: MoviePlexViewModel
    @StateObject var podcastReviewViewModel: MoviePodcastReviewViewModel
    @StateObject var articleReviewViewModel: MovieArticleReviewViewModel
    let apiService: TMDBAPIService
    let discoverMovieByKeywordRouteBuilder: (Int) -> Route
    let personRouteBuilder: ((Int) -> Route)?
    let photoSlidesRouteBuilder: (([String], Int) -> Route)?
    let pokedexRouteBuilder: (() -> Route)?

    public init(movieRoute: Movie,
                apiService: TMDBAPIService,
                discoverMovieByKeywordRouteBuilder: @escaping (Int) -> Route,
                personRouteBuilder: ((Int) -> Route)? = nil,
                photoSlidesRouteBuilder: (([String], Int) -> Route)? = nil,
                pokedexRouteBuilder: (() -> Route)? = nil) {
        // Convert MovieRouteModel to Movie
        self.init(
            movie: movieRoute,
            apiService: apiService,
            movieDetailViewModel: MovieDetailViewModel(apiService: apiService),
            creditsViewModel: MovieCastingViewModel(apiService: apiService),
            watchProvidersViewModel: MovieWatchProvidersViewModel(apiService: apiService),
            ostViewModel: MovieOSTViewModel(),
            jellyfinViewModel: MovieJellyfinViewModel(),
            plexViewModel: MoviePlexViewModel(),
            podcastReviewViewModel: MoviePodcastReviewViewModel(),
            articleReviewViewModel: MovieArticleReviewViewModel(),
            discoverMovieByKeywordRouteBuilder: discoverMovieByKeywordRouteBuilder,
            personRouteBuilder: personRouteBuilder,
            photoSlidesRouteBuilder: photoSlidesRouteBuilder,
            pokedexRouteBuilder: pokedexRouteBuilder
        )
    }

    public init(movieId: Int,
                apiService: TMDBAPIService,
                discoverMovieByKeywordRouteBuilder: @escaping (Int) -> Route,
                personRouteBuilder: ((Int) -> Route)? = nil,
                photoSlidesRouteBuilder: (([String], Int) -> Route)? = nil,
                pokedexRouteBuilder: (() -> Route)? = nil) {
        self.init(
            movieRoute: Movie.placeholder(id: movieId),
            apiService: apiService,
            discoverMovieByKeywordRouteBuilder: discoverMovieByKeywordRouteBuilder,
            personRouteBuilder: personRouteBuilder,
            photoSlidesRouteBuilder: photoSlidesRouteBuilder,
            pokedexRouteBuilder: pokedexRouteBuilder
        )
    }

    /// Designated initializer, also used by previews to inject view models in a chosen state.
    init(movie: Movie,
         apiService: TMDBAPIService,
         movieDetailViewModel: MovieDetailViewModel,
         creditsViewModel: MovieCastingViewModel,
         watchProvidersViewModel: MovieWatchProvidersViewModel,
         ostViewModel: MovieOSTViewModel,
         jellyfinViewModel: MovieJellyfinViewModel,
         plexViewModel: MoviePlexViewModel,
         podcastReviewViewModel: MoviePodcastReviewViewModel,
         articleReviewViewModel: MovieArticleReviewViewModel,
         discoverMovieByKeywordRouteBuilder: @escaping (Int) -> Route,
         personRouteBuilder: ((Int) -> Route)? = nil,
         photoSlidesRouteBuilder: (([String], Int) -> Route)? = nil,
         pokedexRouteBuilder: (() -> Route)? = nil) {
        self.movie = movie
        self.apiService = apiService
        _movieDetailViewModel = StateObject(wrappedValue: movieDetailViewModel)
        _creditsViewModel = StateObject(wrappedValue: creditsViewModel)
        _watchProvidersViewModel = StateObject(wrappedValue: watchProvidersViewModel)
        _ostViewModel = StateObject(wrappedValue: ostViewModel)
        _jellyfinViewModel = StateObject(wrappedValue: jellyfinViewModel)
        _plexViewModel = StateObject(wrappedValue: plexViewModel)
        _podcastReviewViewModel = StateObject(wrappedValue: podcastReviewViewModel)
        _articleReviewViewModel = StateObject(wrappedValue: articleReviewViewModel)
        self.discoverMovieByKeywordRouteBuilder = discoverMovieByKeywordRouteBuilder
        self.personRouteBuilder = personRouteBuilder
        self.photoSlidesRouteBuilder = photoSlidesRouteBuilder
        self.pokedexRouteBuilder = pokedexRouteBuilder
    }

    public var body: some View {
        ZStack(alignment: .bottom) {
            List {
                Section {
                    MovieCoverRow(movie: displayedMovie)
                        .frame(height: 250)
                }
                if movieDetailViewModel.state.errorMessage != nil {
                    Section {
                        SectionRetryView(message: L10n.detailLoadFailed) {
                            await movieDetailViewModel.reload(movieId: movie.id)
                        }
                    }
                }
                Section {
                    MovieOverview(movie: displayedMovie)
                }
                Section {
                    MovieOSTSection(ostViewModel: ostViewModel)
                }
                if let photoSlidesRouteBuilder, !displayedMovie.photoPaths.isEmpty {
                    Section {
                        PhotoCarouselView(
                            title: L10n.photosSectionTitle,
                            imagePaths: displayedMovie.photoPaths,
                            photoSlidesRouteBuilder: photoSlidesRouteBuilder
                        )
                    }
                }
                Section {
                    if let kwList = displayedMovie.keywords?.keywords, !kwList.isEmpty {
                        MovieKeywords(
                            keywords: kwList,
                            discoverMovieByKeywordRouteBuilder: discoverMovieByKeywordRouteBuilder
                        )
                    }
                    if let locations = extractLocations(from: displayedMovie.overview), !locations.isEmpty {
                        MovieLocations(locations: locations)
                    }
                    if let pokedexRouteBuilder, PokemonMovieMatcher.shouldShowPokedexButton(for: displayedMovie) {
                        NavigationLink(value: pokedexRouteBuilder()) {
                            Label(L10n.pokedexOpen, systemImage: "sparkles")
                        }
                    }
                    MovieCreditSection(
                        movieId: movie.id,
                        creditsViewModel: creditsViewModel,
                        personRouteBuilder: personRouteBuilder
                    )
                }
                Section {
                    MovieWatchProvidersSection(movieId: movie.id, watchProvidersViewModel: watchProvidersViewModel)
                }
                MovieServerSection(
                    movieTitle: displayedMovie.userTitle,
                    movieId: movie.id,
                    movieYear: displayedYear,
                    jellyfinViewModel: jellyfinViewModel,
                    plexViewModel: plexViewModel
                )
                if podcastReviewViewModel.isVisible {
                    Section {
                        MoviePodcastReviewSection(podcastReviewViewModel: podcastReviewViewModel)
                    }
                }
                if articleReviewViewModel.isVisible {
                    Section {
                        MovieArticleReviewSection(articleReviewViewModel: articleReviewViewModel)
                    }
                }
            }
            .listStyle(PlainListStyle())
            .modifier(MovieDetailPageTitle(title: displayedMovie.userTitle))
        }
        // Separate tasks so the two requests run concurrently instead of being serialised.
        // SwiftUI cancels them when the page goes away, and each view model only loads once.
        .task {
            await movieDetailViewModel.load(movieId: movie.id)
        }
        .task {
            await watchProvidersViewModel.load(movieId: movie.id)
        }
        // The title starts as the placeholder and changes once the detail resolves, which is what
        // the previous `onChange` was for.
        .task(id: displayedMovie.userTitle) {
            await ostViewModel.load(for: displayedMovie.userTitle)
        }
        // A new appearance may follow a server or user change in Settings. Revalidate against
        // the current session even when the title is unchanged; the task also restarts when the
        // placeholder resolves into the real title.
        .task(id: MovieJellyfinQuery(title: displayedMovie.userTitle, tmdbID: movie.id)) {
            await jellyfinViewModel.reload(title: displayedMovie.userTitle, tmdbID: movie.id)
        }
        .task(id: MoviePlexQuery(title: displayedMovie.userTitle, year: displayedYear)) {
            await plexViewModel.reload(title: displayedMovie.userTitle, year: displayedYear)
        }
        // IGN titles its episodes in English, which is TMDB's `title` (the detail request asks for no other
        // language); `userTitle` is the original-language one.
        .task(id: displayedMovie.title) {
            await podcastReviewViewModel.load(title: displayedMovie.title, releaseDate: displayedMovie.releaseDateFormatted)
        }
        // Same English title as the podcast; its own task so neither lookup waits on the other.
        .task(id: displayedMovie.title) {
            await articleReviewViewModel.load(title: displayedMovie.title, releaseDate: displayedMovie.releaseDateFormatted)
        }
        // Leaving the page, or pushing another one on top, shouldn't leave the review talking in the background.
        .onDisappear {
            podcastReviewViewModel.player.pause()
        }
    }

    var displayedMovie: Movie {
        movieDetailViewModel.state.value ?? movie
    }

    /// Plex search hits carry no TMDB id, so the year is what tells a remake apart.
    var displayedYear: Int? {
        displayedMovie.releaseDate.flatMap { Int($0.prefix(4)) }
    }

    private func extractLocations(from overview: String) -> [String]? {
        let locations = overview.detectGeographicalEntities(in: overview)
        return locations.isEmpty ? nil : locations
    }
}

#if DEBUG
#Preview {
    TMDBMovieDetailPreviewCatalog.detailPage.view
}

#Preview("Pokédex link") {
    TMDBMovieDetailPreviewCatalog.pokedexLink.view
}
#endif
