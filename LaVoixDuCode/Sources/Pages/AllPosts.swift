import Foundation
import Ignite

/// Lists every article, divided by year.
struct AllPosts: StaticPage {
    @Environment(\.articles) private var articles

    var title = "すべての記事"
    var description = "すべての記事の一覧です。"
    var path = "posts"

    private var years: [(year: Int, articles: [Article])] {
        Dictionary(grouping: articles.all, by: \.date.publishedYear)
            .sorted { $0.key > $1.key }
            .map { (year: $0.key, articles: $0.value) }
    }

    var body: some HTML {
        Text("All posts")
            .font(.title1)

        ForEach(years) { year in
            Section {
                Text("\(year.year)")
                    .font(.title2)
                PostList(articles: year.articles)
            }
            .class("mt-4")
        }
    }
}
