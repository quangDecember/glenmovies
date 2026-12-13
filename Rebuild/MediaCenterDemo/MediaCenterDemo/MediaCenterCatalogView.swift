#if DEBUG
import MediaCenter
import SwiftUI

/// Every `MediaCenter` preview, a tap away. Each opens in a sheet because most are whole screens with their own
/// navigation; swipe down to close.
struct MediaCenterCatalogView: View {
    @State private var selected: MediaCenterPreviewCatalog?

    var body: some View {
        List(MediaCenterPreviewCatalog.allCases) { preview in
            Button {
                selected = preview
            } label: {
                Text(verbatim: preview.rawValue)
            }
            .accessibilityIdentifier("mediaCenterDemo.catalog.\(preview.rawValue)")
        }
        .navigationTitle(Text(.componentsTitle))
        .sheet(item: $selected) { $0.view }
    }
}

#Preview {
    NavigationStack {
        MediaCenterCatalogView()
    }
}
#endif
