import CoreFeatures
import PhotoListViewer
import Pokedex
import SwiftUI
import Swinject
import TMDB_Discover
import TMDB_Feed
import TMDB_MovieDetail
import TMDB_Person
import TMDB_Shared_Backend
import TMDB_Shared_UI
import TMDB_TVShowDetail
@available(iOS 16.0, *)
public struct TMDBNavigationDestinations: ViewModifier {
    let container: Container
    private var navigationInterceptor: TMDBNavigationInterceptor? {
        container.resolve(TMDBNavigationInterceptor.self)
    }

    private var analyticsTracker: AnalyticsTracker? {
        get {
            return container.resolve(AnalyticsTracker.self)
        }
    }

    private var mediaAccount: TMDBMediaAccountContext? {
        guard let service = container.resolve((any TMDBMediaAccountServicing).self),
              let authentication = container.resolve(AuthenticationViewModel.self) else { return nil }
        return TMDBMediaAccountContext(service: service, authentication: authentication)
    }

    @ViewBuilder
    func destinationView(_ route: TMDBRoute) -> some View {
        switch route {
        case let .movieDetail(movie, window):
            MovieDetailPager(
                movies: (window.isEmpty ? [movie] : window).map { $0.toMovieDetailModel() },
                selectedMovieId: movie.id,
                apiService: container.resolve(TMDBAPIService.self)!,
                discoverMovieByKeywordRouteBuilder: {keywordId in
                    TMDBRoute.movieList(.keyword(keywordId))
                },
                personRouteBuilder: { personId in
                    TMDBRoute.personDetail(personId)
                },
                photoSlidesRouteBuilder: { imagePaths, initialIndex in
                    TMDBRoute.photoSlides(PhotoSlidesRouteModel(imagePaths: imagePaths, initialIndex: initialIndex))
                },
                pokedexRouteBuilder: {
                    TMDBRoute.pokedex
                }
            )
            .environment(\.tmdbMediaAccount, mediaAccount)
        case let .tvShowDetail(tvShowId):
            let api = container.resolve(TMDBAPIService.self)!
            TVShowDetailView(tvShowId: tvShowId, apiService: api)
                .environmentObject(ThemeManager.shared)
                .environment(\.tmdbMediaAccount, mediaAccount)
        case let .personDetail(personId):
            PersonDetailPage(
                personId: personId,
                apiService: container.resolve(TMDBAPIService.self)!,
                movieRouteBuilder: { movieId in
                    TMDBRoute.movieDetail(MovieRouteModel(id: movieId))
                }
            )
            .zoomTransitionDestination(id: TMDBRoute.personDetail(personId))
        case let .photoSlides(model):
            PhotoSlidesPage(imagePaths: model.imagePaths, initialIndex: model.initialIndex)
        case .pokedex:
            PokedexView()
                // The Pokédex link lives on the movie page, so its strings do too.
                .navigationTitle(TMDB_MovieDetail.L10n.pokedexTitle)
        case let .movieList(params):
            FeedTabsPage(
                apiService: container.resolve(TMDBAPIService.self)!,
                additionalParams: params,
                analyticsTracker: analyticsTracker,
                detailRouteBuilder: TMDBRoute.movie(_:in:),
                tvShowDetailRouteBuilder: { tvShow in TMDBRoute.tvShowDetail(tvShow.id) }
            )
        case let .tvShowList(type):
            TMDB_Discover.DiscoverListPage(
                container: container,
                apiKey: container.resolve(String.self, name: "tmdbApiKey")!,
                type: type
            ) { id, mediaType in
                switch mediaType {
                case .movie:
                    TMDBRoute.movieDetail(MovieRouteModel(id: id))
                case .tv:
                    TMDBRoute.tvShowDetail(id)
                }
            }
        }
    }

    public func body(content: Content) -> some View {
        content
            .navigationDestination(for: TMDBRoute.self) { route in
                self.navigationInterceptor?.willNavigate(to: route)
                return destinationView(route)
            }
    }
}

/// Renders a route as a standalone page — used by the column-based shells, which show a route
/// as the *root* of another column instead of pushing it onto a stack.
@available(iOS 16.0, *)
public struct TMDBRouteView: View {
    let route: TMDBRoute
    let container: Container

    public init(route: TMDBRoute, container: Container) {
        self.route = route
        self.container = container
    }

    public var body: some View {
        TMDBNavigationDestinations(container: container).destinationView(route)
    }
}

// View extension for easier usage
@available(iOS 16.0, *)
public extension View {
    func withTMDBNavigationDestinations(container: Container) -> some View {
        modifier(TMDBNavigationDestinations(container: container))
    }
}

#if DEBUG
#Preview {
    TMDBPreviewCatalog.photoSlidesRoute.view
}
#endif
