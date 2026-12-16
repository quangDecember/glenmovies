import TMDB_Shared_Backend
@testable import TMDB_Shared_UI
import XCTest

final class TMDBMediaAccountActionsStoreTests: XCTestCase {
    @MainActor
    func testLoadsSavedValuesAndUpdatesEachListIndependently() async throws {
        let media = TMDBAccountMedia.movie(550)
        let service = AccountServiceStub(state: .init(isFavorite: true, isWatchlisted: false))
        let store = TMDBMediaAccountActionsStore()

        await store.load(media, using: service)
        XCTAssertEqual(store.state, .init(isFavorite: true, isWatchlisted: false))

        try await store.toggle(.watchlist, for: media, using: service)
        XCTAssertEqual(store.state, .init(isFavorite: true, isWatchlisted: true))

        try await store.toggle(.favorite, for: media, using: service)
        XCTAssertEqual(store.state, .init(isFavorite: false, isWatchlisted: true))

        let updates = await service.updates
        XCTAssertEqual(updates, [.watchlist(media, true), .favorite(media, false)])
    }

    @MainActor
    func testRetriesFailedLoadAndKeepsLastConfirmedStateAfterRejectedUpdate() async {
        let media = TMDBAccountMedia.tv(1399)
        let state = TMDBMediaAccountState(isFavorite: false, isWatchlisted: true)
        let service = AccountServiceStub(state: state, failFirstLoad: true, rejectUpdates: true)
        let store = TMDBMediaAccountActionsStore()

        await store.load(media, using: service)
        XCTAssertEqual(store.phase, .failed)

        await store.load(media, using: service)
        XCTAssertEqual(store.phase, .ready(state))

        do {
            try await store.toggle(.watchlist, for: media, using: service)
            XCTFail("Expected the update to fail")
        } catch {
            XCTAssertEqual(error as? TMDBMediaAccountError, .updateRejected)
        }
        XCTAssertEqual(store.phase, .ready(state))
        XCTAssertNil(store.saving)
    }
}

private actor AccountServiceStub: TMDBMediaAccountServicing {
    enum Update: Equatable {
        case favorite(TMDBAccountMedia, Bool)
        case watchlist(TMDBAccountMedia, Bool)
    }

    let state: TMDBMediaAccountState
    let rejectUpdates: Bool
    var failFirstLoad: Bool
    private(set) var updates: [Update] = []

    init(state: TMDBMediaAccountState, failFirstLoad: Bool = false, rejectUpdates: Bool = false) {
        self.state = state
        self.failFirstLoad = failFirstLoad
        self.rejectUpdates = rejectUpdates
    }

    func accountState(for media: TMDBAccountMedia) async throws -> TMDBMediaAccountState {
        if failFirstLoad {
            failFirstLoad = false
            throw TMDBMediaAccountError.signInRequired
        }
        return state
    }

    func setFavorite(_ favorite: Bool, for media: TMDBAccountMedia) async throws {
        guard !rejectUpdates else { throw TMDBMediaAccountError.updateRejected }
        updates.append(.favorite(media, favorite))
    }

    func setWatchlisted(_ watchlisted: Bool, for media: TMDBAccountMedia) async throws {
        guard !rejectUpdates else { throw TMDBMediaAccountError.updateRejected }
        updates.append(.watchlist(media, watchlisted))
    }
}
