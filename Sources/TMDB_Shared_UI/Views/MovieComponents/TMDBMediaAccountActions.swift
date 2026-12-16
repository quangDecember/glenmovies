import SwiftUI
import TMDB_Shared_Backend

public struct TMDBMediaAccountContext {
    let service: any TMDBMediaAccountServicing
    let authentication: AuthenticationViewModel

    public init(service: any TMDBMediaAccountServicing, authentication: AuthenticationViewModel) {
        self.service = service
        self.authentication = authentication
    }
}

public extension EnvironmentValues {
    @Entry var tmdbMediaAccount: TMDBMediaAccountContext?
}

/// Favorite and watchlist controls for a single movie or TV show.
public struct TMDBMediaAccountActions: View {
    @Environment(\.tmdbMediaAccount) private var account
    private let media: TMDBAccountMedia

    public init(media: TMDBAccountMedia) {
        self.media = media
    }

    public var body: some View {
        if let account {
            ConnectedMediaAccountActions(media: media, service: account.service, authentication: account.authentication)
                .id(media)
        } else {
            MediaAccountButtons(state: nil, saving: nil) { _ in }
                .disabled(true)
        }
    }
}

private struct ConnectedMediaAccountActions: View {
    private enum Notice: Equatable {
        case signIn
        case signInFailed
        case updateFailed

        var message: String {
            switch self {
            case .signIn: L10n.DetailAccount.signInMessage
            case .signInFailed: L10n.DetailAccount.signInFailed
            case .updateFailed: L10n.DetailAccount.updateFailed
            }
        }
    }

    let media: TMDBAccountMedia
    let service: any TMDBMediaAccountServicing
    @ObservedObject var authentication: AuthenticationViewModel
    @State private var store = TMDBMediaAccountActionsStore()
    @State private var notice: Notice?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            MediaAccountButtons(
                state: authentication.isAuthenticated ? store.state : nil,
                saving: store.saving,
                action: select
            )
            .disabled(authentication.isLoading || (authentication.isAuthenticated && (store.state == nil || store.saving != nil)))

            if authentication.isAuthenticated, store.phase == .failed {
                Text(L10n.DetailAccount.loadFailed)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Button(L10n.DetailAccount.retry) {
                    Task { await store.load(media, using: service) }
                }
                .buttonStyle(.bordered)
            }
        }
        .task(id: authentication.isAuthenticated) {
            if authentication.isAuthenticated {
                await store.load(media, using: service)
            } else {
                store.reset()
            }
        }
        .alert(
            notice == .signIn ? L10n.DetailAccount.signInTitle : L10n.DetailAccount.errorTitle,
            isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }),
            presenting: notice
        ) { notice in
            if notice == .signIn {
                Button(L10n.DetailAccount.signIn, action: signIn)
                Button(L10n.DetailAccount.cancel, role: .cancel) {}
            } else {
                Button(L10n.DetailAccount.ok, role: .cancel) {}
            }
        } message: { notice in
            Text(notice.message)
        }
    }

    private func select(_ action: TMDBMediaAccountActionsStore.Action) {
        guard authentication.isAuthenticated else {
            notice = .signIn
            return
        }
        Task {
            do {
                try await store.toggle(action, for: media, using: service)
            } catch {
                if authentication.isAuthenticated { notice = .updateFailed }
            }
        }
    }

    private func signIn() {
        Task {
            guard !authentication.isAuthenticated, !authentication.isLoading else { return }
            await authentication.signIn()
            if !authentication.isAuthenticated { notice = .signInFailed }
        }
    }
}

private struct MediaAccountButtons: View {
    let state: TMDBMediaAccountState?
    let saving: TMDBMediaAccountActionsStore.Action?
    let action: (TMDBMediaAccountActionsStore.Action) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 12))
        layout {
            button(.favorite, title: L10n.DetailAccount.favorite, symbol: "heart", selected: state?.isFavorite == true)
            button(.watchlist, title: L10n.DetailAccount.watchlist, symbol: "bookmark", selected: state?.isWatchlisted == true)
        }
        .controlSize(.large)
    }

    private func button(
        _ kind: TMDBMediaAccountActionsStore.Action,
        title: String,
        symbol: String,
        selected: Bool
    ) -> some View {
        Button {
            action(kind)
        } label: {
            Label {
                Text(title)
            } icon: {
                if saving == kind {
                    ProgressView().controlSize(.small)
                } else {
                    Image(systemName: selected ? "\(symbol).fill" : symbol)
                }
            }
        }
        .buttonStyle(.bordered)
        .tint(selected ? .accentColor : .primary)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityIdentifier(kind == .favorite ? "tmdb.favorite" : "tmdb.watchlist")
    }
}

#if DEBUG
#Preview("Signed in") {
    ConnectedMediaAccountActions(
        media: .movie(550),
        service: PreviewTMDBMediaAccountService(isFavorite: true),
        authentication: AuthenticationViewModel(authService: PreviewAuthenticationService(isAuthenticated: true))
    )
    .padding()
}

#Preview("Signed out") {
    ConnectedMediaAccountActions(
        media: .tv(1399),
        service: PreviewTMDBMediaAccountService(),
        authentication: AuthenticationViewModel(authService: PreviewAuthenticationService(isAuthenticated: false))
    )
    .padding()
}
#endif
