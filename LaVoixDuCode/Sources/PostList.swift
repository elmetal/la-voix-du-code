import Foundation
import Ignite

/// The dates and titles of articles, as shown on Home and the list pages.
struct PostList: HTML {
    @Environment(\.site) private var site

    let articles: [Article]

    var body: some HTML {
        List {
            ForEach(articles) { article in
                ListItem {
                    Time(article.formattedDate, dateTime: article.date)
                        .class("font-monospace", "text-nowrap", "text-body-secondary")
                    Link(article.title, target: site.sitePath(article.path))
                }
                // Narrow screens put the date above the title, so that wrapped titles stay readable.
                .class("d-flex", "flex-column", "flex-md-row", "column-gap-3", "py-2")
            }
        }
        .class("list-unstyled")
    }
}
