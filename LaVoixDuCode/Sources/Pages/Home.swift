import Foundation
import Ignite

struct Home: StaticPage {
    var title = "La voix du code"
    var description = "elmetalのブログです。Swiftやアプリ開発、ゲームのことなどを書いています。"
    
    @Environment(\.articles) private var articles
    @Environment(\.site) private var site
    
    var body: some HTML {
        Section {
            Text("Latest posts").font(.title1)
            PostList(articles: Array(articles.all.prefix(5)))
            Link("すべての記事を見る", target: site.sitePath("posts"))
        }
        .padding(.vertical, .large)
    }
}
