import Foundation
import Ignite

struct MainLayout: Layout {
    var body: some Document {
        Body {
            SiteNavigation()
            content
            IgniteFooter()
        }
    }
}

private struct SiteNavigation: HTML {
    @Environment(\.articles) private var articles
    @Environment(\.site) private var site

    var body: some HTML {
        NavigationBar(logo: Link(site.name, target: site.sitePath(""))) {
            Link("Home", target: site.sitePath(""))
            Link("All posts", target: site.sitePath("tags"))
            Dropdown("Tags") {
                for tag in articles.allTags {
                    Link(tag, target: site.sitePath(tagPath(tag)))
                }
            }
            Link(Label("GitHub", systemImage: "github"), target: "https://github.com/elmetal/la-voix-du-code")
                .target(.blank)
                .relationship(.external, .noOpener)
        }
        .navigationItemAlignment(.trailing)
        .padding(.bottom, .large)
    }
}
