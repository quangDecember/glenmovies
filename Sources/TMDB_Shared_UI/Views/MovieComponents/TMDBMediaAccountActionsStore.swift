import Foundation
import Observation
import TMDB_Shared_Backend

@MainActor @Observable
final class TMDBMediaAccountActionsStore {
    enum Action: Equatable {
        case favorite
        case watchlist
    }

    enum Phase: Equatable {
        case loading
        case ready(TMDBMediaAccountState)
        case failed
    }

    private(set) var phase: Phase = .loading
    private(set) var saving: Action?
    @ObservationIgnored private var generation = 0

    var state: TMDBMediaAccountState? {
        guard case let .ready(state) = phase else { return nil }
        return state
    }

    func reset() {
        generation += 1
        phase = .loading
        saving = nil
    }

    func load(_ media: TMDBAccountMedia, using service: any TMDBMediaAccountServicing) async {
        guard saving == nil else { return }
        reset()
        let loadGeneration = generation
        do {
            let state = try await service.accountState(for: media)
            guard loadGeneration == generation, !Task.isCancelled else { return }
            phase = .ready(state)
        } catch {
            guard loadGeneration == generation, !Task.isCancelled else { return }
            phase = .failed
        }
    }

    func toggle(_ action: Action, for media: TMDBAccountMedia, using service: any TMDBMediaAccountServicing) async throws {
        guard let state, saving == nil else { return }
        let updateGeneration = generation
        saving = action
        defer {
            if updateGeneration == generation { saving = nil }
        }

        let updated: TMDBMediaAccountState
        do {
            switch action {
            case .favorite:
                try await service.setFavorite(!state.isFavorite, for: media)
                updated = TMDBMediaAccountState(isFavorite: !state.isFavorite, isWatchlisted: state.isWatchlisted)
            case .watchlist:
                try await service.setWatchlisted(!state.isWatchlisted, for: media)
                updated = TMDBMediaAccountState(isFavorite: state.isFavorite, isWatchlisted: !state.isWatchlisted)
            }
        } catch {
            guard updateGeneration == generation else { return }
            throw error
        }
        guard updateGeneration == generation else { return }
        phase = .ready(updated)
    }
}
