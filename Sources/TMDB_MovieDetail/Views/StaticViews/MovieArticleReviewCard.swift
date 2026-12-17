import RSS_Shared_Backend
import SwiftUI

/// A written review's thumbnail, title, site, critic, date and a three-line summary; tapping it opens the article.
/// The link has a plain style, so it hit-tests on its own inside a `List` row instead of the whole row taking the tap.
struct MovieArticleReviewCard: View {
    let article: ReviewArticle

    var body: some View {
        Link(destination: article.link) {
            HStack(alignment: .top, spacing: 12) {
                AsyncImage(url: article.imageURL) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color.secondary.opacity(0.2)
                        .overlay {
                            Image(systemName: "newspaper.fill")
                                .foregroundStyle(.secondary)
                        }
                }
                .frame(width: 112, height: 63)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {
                    Text(article.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                    if let details {
                        Text(details)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    if let summary = article.summary {
                        Text(summary)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .lineLimit(3)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(L10n.articleReviewOpenHint)
        .accessibilityIdentifier("movieDetail.articleReview.card")
    }

    /// The site, critic and publish date, e.g. "ign.com · Tom Jorgensen · Dec 9, 2026"; nil when there are none.
    var details: String? {
        let parts = [article.site, article.author, article.publishedAt?.formatted(date: .abbreviated, time: .omitted)]
            .compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: L10n.articleReviewDetailsSeparator)
    }
}

#if DEBUG
#Preview("Card") {
    List {
        MovieArticleReviewCard(article: .preview)
    }
}

#Preview("Variants") {
    List(ReviewArticle.previews) {
        MovieArticleReviewCard(article: $0)
    }
}
#endif
