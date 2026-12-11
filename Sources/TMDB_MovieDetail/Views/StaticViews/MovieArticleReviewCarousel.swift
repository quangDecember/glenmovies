import RSS_Shared_Backend
import SwiftUI

/// Written reviews from several sites side by side. Each card is 85% of the row wide so the next one peeks in, swiping
/// snaps card by card, and every card stays its own plain-style link, so a tap opens that card's article.
struct MovieArticleReviewCarousel: View {
    let articles: [ReviewArticle]

    var body: some View {
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: 12) {
                ForEach(articles) { article in
                    MovieArticleReviewCard(article: article)
                        .padding(12)
                        .frame(maxHeight: .infinity, alignment: .top)
                        .background(.fill.tertiary, in: .rect(cornerRadius: 12))
                        .containerRelativeFrame(.horizontal) { width, _ in width * 0.85 }
                }
            }
            // Every card as tall as the tallest, so the backgrounds line up.
            .fixedSize(horizontal: false, vertical: true)
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollIndicators(.hidden)
        .accessibilityIdentifier("movieDetail.articleReview.carousel")
    }
}

#if DEBUG
#Preview("Two sources") {
    TMDBMovieDetailPreviewCatalog.articleReviewTwoSources.view
}

#Preview("Three, long titles") {
    List {
        MovieArticleReviewCarousel(articles: ReviewArticle.previews)
    }
}
#endif
