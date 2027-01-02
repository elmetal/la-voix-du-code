import Foundation
import Ignite

@main
struct IgniteWebsite {
    static func main() async {
        var site = Blog()

        do {
            try await site.publish()
            // Work around Ignite's subsite script paths until Script uses assetPath().
            try PublishedScriptPaths.fix(in: "Build", basePath: site.url.path)
            try PublishedHomeTitle.fix(in: "Build", siteName: site.name, titleSuffix: site.titleSuffix)
            try PublishedSwiftGrammar.fix(in: "Build")
        } catch {
            print(error.localizedDescription)
        }
    }
}

private enum PublishedScriptPaths {
    static func fix(in buildDirectory: String, basePath: String) throws {
        let basePath = normalized(basePath)

        guard basePath.isEmpty == false else {
            return
        }

        let buildDirectoryURL = URL(fileURLWithPath: buildDirectory)

        guard let files = FileManager.default.enumerator(
            at: buildDirectoryURL,
            includingPropertiesForKeys: nil
        ) else {
            return
        }

        for case let fileURL as URL in files where fileURL.pathExtension == "html" {
            let html = try String(contentsOf: fileURL, encoding: .utf8)
            let fixedHTML = html.replacingOccurrences(
                of: #"src="/js/"#,
                with: #"src="\#(basePath)/js/"#
            )

            if fixedHTML != html {
                try fixedHTML.write(to: fileURL, atomically: true, encoding: .utf8)
            }
        }
    }

    private static func normalized(_ path: String) -> String {
        let components = path.split(separator: "/")
        return components.isEmpty ? "" : "/" + components.joined(separator: "/")
    }
}

struct Blog: Site {
    @Environment(\.articles) private var articles

    var name = "La voix du code"
    var titleSuffix = " | La voix du code"
    var language = Language.japanese
    var url = URL(static: "https://elmetal.github.io/la-voix-du-code")
    var builtInIconsEnabled = true
    var lightTheme: (any Theme)? = LightTheme()
    var darkTheme: (any Theme)? = DarkTheme()
    var syntaxHighlighterConfiguration = SyntaxHighlighterConfiguration(languages: [.swift])

    var author = "elmetal"

    /// Describes the blog in the RSS feed.
    var description: String? { homePage.description }
    var feedConfiguration = FeedConfiguration(mode: .full, contentCount: 20)

    var homePage = Home()
    var errorPage = NotFound()
    var layout = MainLayout()
    var articlePages: [any ArticlePage] { BlogArticle() }
    var staticPages: [any StaticPage] {
        AllPosts()
        Tags()
        for tag in articles.allTags {
            TaggedPosts(tag: tag)
        }
    }
    var articleRenderer: FootnoteArticleRenderer.Type { FootnoteArticleRenderer.self }
    var prettifyHTML = false
}
