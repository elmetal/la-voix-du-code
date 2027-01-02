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
            ForEach(articles.all.prefix(upTo: 5)) { article in
                HStack {
                    Text(article.formattedDate)
                        .class("font-monospace")
                    Text {
                        Link(article.title, target: site.sitePath(article.path))
                    }
                }
            }
        }
        .padding(.vertical, .large)
    }
}
