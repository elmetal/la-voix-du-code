import Foundation
import Ignite

struct MainLayout: Layout {
    var body: some Document {
        Head {
            MetaLink(href: "/css/code.css", rel: .stylesheet)
        }
        Body {
            SiteNavigation()
            content
            IgniteFooter()
        }
    }
}

private struct SiteNavigation: HTML {
    @Environment(\.site) private var site

    var body: some HTML {
        NavigationBar(logo: Link(site.name, target: site.sitePath(""))) {
            Link("Home", target: site.sitePath(""))
            Link("All posts", target: site.sitePath("posts"))
            Link("Tags", target: site.sitePath("tags"))
            Link(Label("GitHub", systemImage: "github"), target: "https://github.com/elmetal/la-voix-du-code")
                .target(.blank)
                .relationship(.external, .noOpener)
            Link(Label("RSS", systemImage: "rss"), target: site.sitePath("feed.rss"))
        }
        .navigationItemAlignment(.trailing)
        .padding(.bottom, .large)
    }
}
