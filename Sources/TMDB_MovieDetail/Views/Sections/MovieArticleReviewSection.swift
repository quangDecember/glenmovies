import SwiftUI

/// The movie's written review from IGN, opened in the browser. The page leaves the section out when there is none.
@available(iOS 16.0, *)
public struct MovieArticleReviewSection: View {
    @ObservedObject var articleReviewViewModel: MovieArticleReviewViewModel

    public init(articleReviewViewModel: MovieArticleReviewViewModel) {
        self.articleReviewViewModel = articleReviewViewModel
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L10n.articleReviewSectionTitle)
                .font(.headline)
                .accessibilityIdentifier("movieDetail.articleReview.section")

            switch articleReviewViewModel.state {
            case .loading:
                HStack(spacing: 8) {
                    ProgressView()
                    Text(L10n.articleReviewLoading)
                        .foregroundStyle(.secondary)
                }

            case let .found(article):
                MovieArticleReviewCard(article: article)

            case let .error(message):
                SectionRetryView(message: message) {
                    await articleReviewViewModel.reload()
                }

            case .notFound:
                EmptyView()
            }
        }
        .padding(.vertical, 4)
    }
}

#if DEBUG
#Preview("Found") {
    TMDBMovieDetailPreviewCatalog.articleReview.view
}

#Preview("Loading") {
    TMDBMovieDetailPreviewCatalog.articleReviewLoading.view
}

#Preview("Error") {
    TMDBMovieDetailPreviewCatalog.articleReviewError.view
}
#endif
