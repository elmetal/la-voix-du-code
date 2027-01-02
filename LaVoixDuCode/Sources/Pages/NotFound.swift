import Ignite

/// The page GitHub Pages shows for URLs that don't exist, published as `404.html`.
struct NotFound: ErrorPage {
    @Environment(\.site) private var site

    // Ignite reads the title and description before setting `error`, so their defaults would be empty.
    var title = "ページが見つかりません"
    var description = "お探しのページは見つかりませんでした。"

    var body: some HTML {
        Section {
            Text(title).font(.title1)
            Text("お探しのページは、URLが変更されたか、削除された可能性があります。")
            List {
                Link("Homeへ戻る", target: site.sitePath(""))
                Link("すべての記事から探す", target: site.sitePath("posts"))
            }
        }
        .padding(.vertical, .large)
    }
}
