import Foundation

public enum TMDBAccountMedia: Hashable, Sendable {
    case movie(Int)
    // swiftlint:disable:next identifier_name
    case tv(Int)

    var type: String {
        switch self {
        case .movie: "movie"
        case .tv: "tv"
        }
    }

    var id: Int {
        switch self {
        case let .movie(id), let .tv(id): id
        }
    }
}

public struct TMDBMediaAccountState: Decodable, Equatable, Sendable {
    public let isFavorite: Bool
    public let isWatchlisted: Bool

    public init(isFavorite: Bool, isWatchlisted: Bool) {
        self.isFavorite = isFavorite
        self.isWatchlisted = isWatchlisted
    }

    private enum CodingKeys: String, CodingKey {
        case isFavorite = "favorite"
        case isWatchlisted = "watchlist"
    }
}

public enum TMDBMediaAccountError: Error, Equatable {
    case signInRequired
    case updateRejected
}

public protocol TMDBMediaAccountServicing {
    func accountState(for media: TMDBAccountMedia) async throws -> TMDBMediaAccountState
    func setFavorite(_ favorite: Bool, for media: TMDBAccountMedia) async throws
    func setWatchlisted(_ watchlisted: Bool, for media: TMDBAccountMedia) async throws
}

public struct TMDBMediaAccountService: TMDBMediaAccountServicing {
    private let apiService: TMDBAPIService

    public init(apiService: TMDBAPIService) {
        self.apiService = apiService
    }

    public func accountState(for media: TMDBAccountMedia) async throws -> TMDBMediaAccountState {
        try await apiService.request(.mediaAccountState(media), authenticatedWith: sessionId())
    }

    public func setFavorite(_ favorite: Bool, for media: TMDBAccountMedia) async throws {
        try await update { accountId in
            switch media {
            case let .movie(id): .setFavoriteMovie(accountId: accountId, movieId: id, favorite: favorite)
            case let .tv(id): .setFavoriteTVShow(accountId: accountId, tvShowId: id, favorite: favorite)
            }
        }
    }

    public func setWatchlisted(_ watchlisted: Bool, for media: TMDBAccountMedia) async throws {
        try await update { accountId in
            .setWatchlisted(accountId: accountId, media: media, watchlisted: watchlisted)
        }
    }

    private func sessionId() throws -> String {
        guard let sessionId = apiService.authRepository.getSessionId(), !sessionId.isEmpty else {
            throw TMDBMediaAccountError.signInRequired
        }
        return sessionId
    }

    private func update(_ endpoint: (String) -> TMDBEndpoint) async throws {
        let sessionId = try sessionId()
        let account: AccountInfoModel = try await apiService.request(.accountInfo, authenticatedWith: sessionId)
        let response: TMDBAccountUpdateResponse = try await apiService.request(
            endpoint(String(account.id)),
            authenticatedWith: sessionId
        )
        guard response.isSuccessful else { throw TMDBMediaAccountError.updateRejected }
    }
}

struct TMDBAccountUpdateResponse: Decodable {
    let statusCode: Int

    var isSuccessful: Bool {
        // TMDB uses distinct codes for success, update, deletion, and no change.
        [1, 12, 13, 40].contains(statusCode)
    }

    private enum CodingKeys: String, CodingKey {
        case statusCode = "status_code"
    }
}
