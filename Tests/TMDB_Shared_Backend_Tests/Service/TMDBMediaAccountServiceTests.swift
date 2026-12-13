import Foundation
@testable import TMDB_Shared_Backend
import XCTest

final class TMDBMediaAccountServiceTests: XCTestCase {
    func testAccountStateIsAuthenticatedAndBypassesCacheForBothMediaTypes() {
        let apiService = TMDBAPIService(apiKey: "test", urlCacheOptions: .enabled)
        let movie = TMDBEndpoint.mediaAccountState(.movie(42))
        let tvShow = TMDBEndpoint.mediaAccountState(.tv(42))

        XCTAssertEqual(movie.path(), "movie/42/account_states")
        XCTAssertEqual(tvShow.path(), "tv/42/account_states")
        for endpoint in [movie, tvShow] {
            XCTAssertEqual(endpoint.httpMethod(), .get)
            XCTAssertTrue(endpoint.needAuthentication())
            XCTAssertEqual(apiService.cachePolicy(for: endpoint), .reloadIgnoringLocalCacheData)
        }
    }

    func testWatchlistSendsExplicitAddAndRemoveValuesForBothMediaTypes() throws {
        for (media, expectedType) in [(TMDBAccountMedia.movie(42), "movie"), (.tv(42), "tv")] {
            for watchlisted in [false, true] {
                let endpoint = TMDBEndpoint.setWatchlisted(accountId: "7", media: media, watchlisted: watchlisted)
                let data = try XCTUnwrap(endpoint.body())
                let body = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])

                XCTAssertEqual(endpoint.path(), "account/7/watchlist")
                XCTAssertEqual(endpoint.httpMethod(), .post)
                XCTAssertTrue(endpoint.needAuthentication())
                XCTAssertEqual(body["media_type"] as? String, expectedType)
                XCTAssertEqual(body["media_id"] as? Int, 42)
                XCTAssertEqual(body["watchlist"] as? Bool, watchlisted)
            }
        }
    }

    func testStateDecodesBothFlagsWithoutRequiringARating() throws {
        let data = Data(#"{"id":42,"favorite":true,"watchlist":false,"rated":false}"#.utf8)
        let state = try JSONDecoder().decode(TMDBMediaAccountState.self, from: data)

        XCTAssertEqual(state, TMDBMediaAccountState(isFavorite: true, isWatchlisted: false))
    }

    func testUpdateAcceptsStatusOnlyResponseAndRejectsAnApplicationError() throws {
        let decoder = JSONDecoder()
        let removed = Data(#"{"status_code":13,"status_message":"Deleted"}"#.utf8)
        let rejected = Data(#"{"status_code":21,"status_message":"Entry not found"}"#.utf8)

        XCTAssertTrue(try decoder.decode(TMDBAccountUpdateResponse.self, from: removed).isSuccessful)
        XCTAssertFalse(try decoder.decode(TMDBAccountUpdateResponse.self, from: rejected).isSuccessful)
    }

    func testLoadingAndUpdatingRequireASignedInAccount() async throws {
        let apiService = TMDBAPIService(apiKey: "test", authRepository: SignedOutAuthRepository())
        let service = TMDBMediaAccountService(apiService: apiService)

        do {
            _ = try await service.accountState(for: .movie(42))
            XCTFail("Expected loading to require a session")
        } catch let error as TMDBMediaAccountError {
            XCTAssertEqual(error, .signInRequired)
        }

        do {
            try await service.setWatchlisted(false, for: .tv(42))
            XCTFail("Expected updating to require a session")
        } catch let error as TMDBMediaAccountError {
            XCTAssertEqual(error, .signInRequired)
        }
    }
}

private struct SignedOutAuthRepository: AuthRepository {
    func getSessionId() -> String? { nil }
    func saveSessionId(_ sessionId: String) throws {}
    func clearSessionId() throws {}
}
