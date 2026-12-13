import Foundation
// swiftlint:disable type_body_length
public enum TMDBEndpoint {
    // Movie Lists
    case popular(page: Int? = nil), topRated(page: Int? = nil), upcoming(page: Int? = nil), nowPlaying(
        page: Int? = nil
    ),
        trending(page: Int? = nil), trendingAll(page: Int? = nil)

    // Movie Details
    case movieDetail(movie: Int)
    case recommended(movie: Int)
    case similar(movie: Int)
    case videos(movie: Int)
    case credits(movie: Int)
    case review(movie: Int)
    case watchProviders(movie: Int)

    // Search
    case searchMovie(
        query: String,
        includeAdult: Bool? = nil,
        language: String? = nil,
        primaryReleaseYear: String? = nil,
        page: Int? = nil,
        region: String? = nil,
        year: String? = nil
    )
    case searchTVShows(
        query: String,
        includeAdult: Bool? = nil,
        language: String? = nil,
        firstAirDateYear: String? = nil,
        page: Int? = nil,
        region: String? = nil,
        year: String? = nil
    )
    case searchKeyword(query: String, page: Int? = nil)
    case searchPerson(
        query: String,
        includeAdult: Bool? = nil,
        language: String? = nil,
        page: Int? = nil
    )
    case searchCollection(
        query: String,
        includeAdult: Bool? = nil,
        language: String? = nil,
        page: Int? = nil,
        region: String? = nil
    )
    case searchCompany(query: String, page: Int? = nil)
    /// `search/multi` — movies, shows and people in one ranked list.
    case searchMulti(
        query: String,
        includeAdult: Bool? = nil,
        language: String? = nil,
        page: Int? = nil
    )

    // Person
    case popularPersons
    case personDetail(person: Int)
    case personMovieCredits(person: Int)
    case personImages(person: Int)

    // Authentication & Account
    case authStep1
    case authNewSession(requestToken: String)
    case logOut
    case accountInfo
    case mediaAccountState(TMDBAccountMedia)

    // Favorites
    case setFavoriteMovie(accountId: String, movieId: Int, favorite: Bool)
    case setFavoriteTVShow(accountId: String, tvShowId: Int, favorite: Bool)
    case getFavoriteMovies(accountId: String)
    case getFavoriteTVShows(accountId: String)

    // Other
    case genres
    case tvGenres
    case discoverMovie(
        keywords: Int? = nil,
        cast: Int? = nil,
        genres: [Int]? = nil,
        watchProviders: [Int]? = nil,
        watchRegion: String? = nil,
        includeAdult: Bool? = nil,
        language: String? = nil,
        page: Int? = nil
    )
    case discoverTV(
        keywords: Int? = nil,
        cast: Int? = nil,
        genres: [Int]? = nil,
        watchProviders: [Int]? = nil,
        watchRegion: String? = nil,
        includeAdult: Bool? = nil,
        language: String? = nil,
        page: Int? = nil
    )

    // Additional Movie Lists
    case topRatedMovies

    // Watchlist
    case getWatchlistTVShows(accountId: String)
    case setWatchlisted(accountId: String, media: TMDBAccountMedia, watchlisted: Bool)

    // TV Shows
    case tvAiringToday(page: Int? = nil)
    case tvOnTheAir(page: Int? = nil)
    case airingTodayTVShows(page: Int? = nil)
    case onTheAirTVShows(page: Int? = nil)

    // TV Show Details
    case tvShowDetail(show: Int)
    case similarTVShows(show: Int, page: Int? = nil)

    // Watch Providers
    case movieWatchProviders(watchRegion: String? = nil)
    case tvWatchProviders(watchRegion: String? = nil)
    case tvShowWatchProviders(show: Int)

    // swiftlint:disable cyclomatic_complexity
    public func path() -> String {
        switch self {
        // Movie Lists
        case .popular:
            return "movie/popular"
        case .topRated:
            return "movie/top_rated"
        case .upcoming:
            return "movie/upcoming"
        case .nowPlaying:
            return "movie/now_playing"
        case .trending:
            return "trending/movie/day"
        case .trendingAll:
            return "trending/all/day"
        // Movie Details
        case let .movieDetail(movie):
            return "movie/\(movie)"
        case let .videos(movie):
            return "movie/\(movie)/videos"
        case let .credits(movie):
            return "movie/\(movie)/credits"
        case let .review(movie):
            return "movie/\(movie)/reviews"
        case let .watchProviders(movie):
            return "movie/\(movie)/watch/providers"
        case let .recommended(movie):
            return "movie/\(movie)/recommendations"
        case let .similar(movie):
            return "movie/\(movie)/similar"
        // Person
        case .popularPersons:
            return "person/popular"
        case let .personDetail(person):
            return "person/\(person)"
        case let .personMovieCredits(person):
            return "person/\(person)/movie_credits"
        case let .personImages(person):
            return "person/\(person)/images"
        // Search
        case .searchMovie:
            return "search/movie"
        case .searchTVShows:
            return "search/tv"
        case .searchKeyword:
            return "search/keyword"
        case .searchPerson:
            return "search/person"
        case .searchCollection:
            return "search/collection"
        case .searchCompany:
            return "search/company"
        case .searchMulti:
            return "search/multi"
        // Authentication & Account
        case .authStep1:
            return "authentication/token/new"
        case .authNewSession:
            return "authentication/session/new"
        case .logOut:
            return "authentication/session"
        case .accountInfo:
            return "account"
        case let .mediaAccountState(media):
            return "\(media.type)/\(media.id)/account_states"
        // Favorites
        case let .setFavoriteMovie(accountId, _, _):
            return "account/\(accountId)/favorite"
        case let .setFavoriteTVShow(accountId, _, _):
            return "account/\(accountId)/favorite"
        case let .getFavoriteMovies(accountId):
            return "account/\(accountId)/favorite/movies"
        case let .getFavoriteTVShows(accountId):
            return "account/\(accountId)/favorite/tv"
        // Other
        case .genres:
            return "genre/movie/list"
        case .tvGenres:
            return "genre/tv/list"
        case .discoverMovie:
            return "discover/movie"
        case .discoverTV:
            return "discover/tv"
        // Additional Movie Lists
        case .topRatedMovies:
            return "movie/top_rated"
        // Watchlist
        case let .getWatchlistTVShows(accountId):
            return "account/\(accountId)/watchlist/tv"
        case let .setWatchlisted(accountId, _, _):
            return "account/\(accountId)/watchlist"
        // TV Shows
        case .tvAiringToday, .airingTodayTVShows:
            return "tv/airing_today"
        case .tvOnTheAir, .onTheAirTVShows:
            return "tv/on_the_air"
        // TV Show Details
        case let .tvShowDetail(show):
            return "tv/\(show)"
        case let .similarTVShows(show, _):
            return "tv/\(show)/similar"
        // Watch Providers
        case .movieWatchProviders:
            return "watch/providers/movie"
        case .tvWatchProviders:
            return "watch/providers/tv"
        case let .tvShowWatchProviders(show):
            return "tv/\(show)/watch/providers"
        }
    }

    // swiftlint:enable cyclomatic_complexity
    func needAuthentication() -> Bool {
        switch self {
        case .accountInfo, .mediaAccountState, .setFavoriteMovie, .setFavoriteTVShow, .getFavoriteMovies, .getFavoriteTVShows,
             .getWatchlistTVShows, .setWatchlisted, .logOut:
            return true
        default:
            return false
        }
    }

    func body() -> Data? {
        switch self {
        case let .setFavoriteMovie(_, movieId, favorite):
            return accountUpdateBody(media: .movie(movieId), field: "favorite", value: favorite)
        case let .setFavoriteTVShow(_, tvShowId, favorite):
            return accountUpdateBody(media: .tv(tvShowId), field: "favorite", value: favorite)
        case let .setWatchlisted(_, media, watchlisted):
            return accountUpdateBody(media: media, field: "watchlist", value: watchlisted)
        default:
            return nil
        }
    }

    private func accountUpdateBody(media: TMDBAccountMedia, field: String, value: Bool) -> Data? {
        let body: [String: Any] = ["media_type": media.type, "media_id": media.id, field: value]
        return try? JSONSerialization.data(withJSONObject: body)
    }

    func extraQuery() -> [String: String]? {
        switch self {
        case let .authNewSession(requestToken):
            return ["request_token": requestToken]
        case .movieDetail:
            let languages = Locale.preferredLanguages.joined(separator: ",")
            return [
                "include_image_language": languages,
                "append_to_response": "keywords,images",
            ]
        case let .popular(page), let .topRated(page), let .upcoming(page), let .nowPlaying(page), let .trending(page), let .trendingAll(page):
            if let page = page {
                return ["page": String(page)]
            }
            return nil
        case let .searchMovie(query, includeAdult, language, primaryReleaseYear, page, region, year):
            return buildSearchMovieParams(
                query: query,
                includeAdult: includeAdult,
                language: language,
                primaryReleaseYear: primaryReleaseYear,
                page: page,
                region: region,
                year: year
            )
        case let .searchTVShows(query, includeAdult, language, firstAirDateYear, page, region, year):
            return buildSearchTVShowsParams(
                query: query,
                includeAdult: includeAdult,
                language: language,
                firstAirDateYear: firstAirDateYear,
                page: page,
                region: region,
                year: year
            )
        case let .discoverMovie(keywords, cast, genres, watchProviders, watchRegion, includeAdult, language, page):
            return buildDiscoverMovieParams(
                keywords: keywords,
                cast: cast,
                genres: genres,
                watchProviders: watchProviders,
                watchRegion: watchRegion,
                includeAdult: includeAdult,
                language: language,
                page: page
            )
        case let .discoverTV(keywords, cast, genres, watchProviders, watchRegion, includeAdult, language, page):
            return buildDiscoverTVParams(
                keywords: keywords,
                cast: cast,
                genres: genres,
                watchProviders: watchProviders,
                watchRegion: watchRegion,
                includeAdult: includeAdult,
                language: language,
                page: page
            )
        case let .tvAiringToday(page), let .tvOnTheAir(page), let .airingTodayTVShows(page), let .onTheAirTVShows(page),
             let .similarTVShows(_, page):
            if let page = page {
                return ["page": String(page)]
            }
            return nil
        case let .searchKeyword(query, page), let .searchCompany(query, page):
            return buildSearchParams(query: query, page: page)
        case let .searchPerson(query, includeAdult, language, page),
             let .searchMulti(query, includeAdult, language, page):
            return buildSearchParams(query: query, includeAdult: includeAdult, language: language, page: page)
        case let .searchCollection(query, includeAdult, language, page, region):
            return buildSearchParams(
                query: query,
                includeAdult: includeAdult,
                language: language,
                page: page,
                region: region
            )
        case let .movieWatchProviders(watchRegion), let .tvWatchProviders(watchRegion):
            if let watchRegion = watchRegion {
                return ["watch_region": watchRegion]
            }
            return nil
        default:
            return nil
        }
    }

    // MARK: - Private Helper Methods

    /// The parameter set every `search/*` endpoint shares. The movie and TV searches take more
    /// filters than this, so they keep their own builders.
    private func buildSearchParams(
        query: String,
        includeAdult: Bool? = nil,
        language: String? = nil,
        page: Int? = nil,
        region: String? = nil
    ) -> [String: String] {
        var params = ["query": query]
        if let includeAdult {
            params["include_adult"] = includeAdult ? "true" : "false"
        }
        if let language {
            params["language"] = language
        }
        if let page {
            params["page"] = String(page)
        }
        if let region {
            params["region"] = region
        }
        return params
    }

    private func buildSearchMovieParams(
        query: String,
        includeAdult: Bool?,
        language: String?,
        primaryReleaseYear: String?,
        page: Int?,
        region: String?,
        year: String?
    ) -> [String: String] {
        var params = ["query": query]

        if let includeAdult = includeAdult {
            params["include_adult"] = includeAdult ? "true" : "false"
        }
        if let language = language {
            params["language"] = language
        }
        if let primaryReleaseYear = primaryReleaseYear {
            params["primary_release_year"] = primaryReleaseYear
        }
        if let page = page {
            params["page"] = String(page)
        }
        if let region = region {
            params["region"] = region
        }
        if let year = year {
            params["year"] = year
        }

        return params
    }

    private func buildSearchTVShowsParams(
        query: String,
        includeAdult: Bool?,
        language: String?,
        firstAirDateYear: String?,
        page: Int?,
        region: String?,
        year: String?
    ) -> [String: String] {
        var params = ["query": query]

        if let includeAdult = includeAdult {
            params["include_adult"] = includeAdult ? "true" : "false"
        }
        if let language = language {
            params["language"] = language
        }
        if let firstAirDateYear = firstAirDateYear {
            params["first_air_date_year"] = firstAirDateYear
        }
        if let page = page {
            params["page"] = String(page)
        }
        if let region = region {
            params["region"] = region
        }
        if let year = year {
            params["year"] = year
        }

        return params
    }

    private func buildDiscoverMovieParams(
        keywords: Int?,
        cast: Int?,
        genres: [Int]?,
        watchProviders: [Int]?,
        watchRegion: String?,
        includeAdult: Bool?,
        language: String?,
        page: Int?
    ) -> [String: String] {
        var params: [String: String] = [:]

        if let keywords = keywords {
            params["with_keywords"] = String(keywords)
        }
        if let cast = cast {
            params["with_cast"] = String(cast)
        }
        if let genres = genres, !genres.isEmpty {
            params["with_genres"] = genres.map(String.init).joined(separator: ",")
        }
        if let watchProviders = watchProviders, !watchProviders.isEmpty {
            params["with_watch_providers"] = watchProviders.map(String.init).joined(separator: ",")
        }
        if let watchRegion = watchRegion {
            params["watch_region"] = watchRegion
        }
        if let includeAdult = includeAdult {
            params["include_adult"] = includeAdult ? "true" : "false"
        }
        if let language = language {
            params["language"] = language
        }
        if let page = page {
            params["page"] = String(page)
        }

        return params
    }

    private func buildDiscoverTVParams(
        keywords: Int?,
        cast: Int?,
        genres: [Int]?,
        watchProviders: [Int]?,
        watchRegion: String?,
        includeAdult: Bool?,
        language: String?,
        page: Int?
    ) -> [String: String] {
        var params: [String: String] = [:]

        if let keywords = keywords {
            params["with_keywords"] = String(keywords)
        }
        if let cast = cast {
            params["with_cast"] = String(cast)
        }
        if let genres = genres, !genres.isEmpty {
            params["with_genres"] = genres.map(String.init).joined(separator: ",")
        }
        if let watchProviders = watchProviders, !watchProviders.isEmpty {
            params["with_watch_providers"] = watchProviders.map(String.init).joined(separator: ",")
        }
        if let watchRegion = watchRegion {
            params["watch_region"] = watchRegion
        }
        if let includeAdult = includeAdult {
            params["include_adult"] = includeAdult ? "true" : "false"
        }
        if let language = language {
            params["language"] = language
        }
        if let page = page {
            params["page"] = String(page)
        }

        return params
    }

    func httpMethod() -> HTTPMethod {
        switch self {
        case .authNewSession, .setFavoriteMovie, .setFavoriteTVShow, .setWatchlisted:
            return .post
        default:
            return .get
        }
    }

    // Keeping the exhaustive endpoint contract in one switch makes additions fail to compile
    // until their response model is selected.
    // swiftlint:disable:next cyclomatic_complexity function_body_length
    public func returnType() throws -> Decodable.Type {
        switch self {
        case .popular, .topRated, .upcoming, .nowPlaying, .trending,
             .recommended, .similar, .searchMovie, .discoverMovie,
             .topRatedMovies, .getFavoriteMovies:
            return MovieListResultModel.self
        case .accountInfo:
            return AccountInfoModel.self
        case .mediaAccountState:
            return TMDBMediaAccountState.self
        case .setFavoriteMovie, .setFavoriteTVShow:
            return FavoriteResponse.self
        case .setWatchlisted:
            return TMDBAccountUpdateResponse.self
        case .getFavoriteTVShows, .getWatchlistTVShows:
            return TVShowListResultModel.self
        case .movieDetail:
            return MovieDetailModel.self
        case .credits:
            return MovieCreditsModel.self
        case .searchTVShows:
            return TVShowListResultModel.self
        case .discoverTV:
            return TVShowListResultModel.self
        case .tvAiringToday, .tvOnTheAir, .airingTodayTVShows, .onTheAirTVShows, .similarTVShows:
            return TVShowListResultModel.self
        case .tvShowDetail:
            return TVShowDetailModel.self
        case .genres, .tvGenres:
            return GenreListModel.self
        case .popularPersons, .searchPerson:
            return PersonListResultModel.self
        case .personDetail:
            return PersonDetail.self
        case .personMovieCredits:
            return PersonMovieCredits.self
        case .personImages:
            return PersonImagesResponse.self
        case .trendingAll:
            return TrendingAllResultModel.self
        case .movieWatchProviders, .tvWatchProviders:
            return WatchProviderListModel.self
        case .watchProviders, .tvShowWatchProviders:
            return WatchProviderResponse.self
        case .videos:
            return MovieVideosResponse.self
        case .review:
            return MovieReviewsResponse.self
        case .searchKeyword:
            return KeywordSearchResultModel.self
        case .searchCollection:
            return CollectionSearchResultModel.self
        case .searchCompany:
            return CompanySearchResultModel.self
        // Same media-type-tagged union as `trending/all`.
        case .searchMulti:
            return TrendingAllResultModel.self
        case .authStep1:
            return RequestTokenResponse.self
        case .authNewSession:
            return SessionResponse.self
        case .logOut:
            return TMDBSuccessResponse.self
        }
    }
}

public struct TMDBAPIResponse {
    public typealias DiscoverTV = TVShowListResultModel
}

// swiftlint:enable type_body_length
