import Foundation
import Testing
@testable import LaVoixDuCode

struct ArticleHeadingTests {
    @Test(arguments: [
        ("## なぜActionのカバレッジ？", #"<h2 id="なぜactionのカバレッジ">なぜActionのカバレッジ？</h2>"#),
        ("### Swift 5.5 async/await", #"<h3 id="swift-55-asyncawait">Swift 5.5 async/await</h3>"#),
        ("## `Array<Int>`の話", #"<h2 id="arrayintの話"><code>Array&lt;Int&gt;</code>の話</h2>"#),
        ("## \\[..<前夜祭\\]", #"<h2 id="前夜祭">[..<前夜祭]</h2>"#),
        ("## ？", #"<h2 id="section">？</h2>"#),
    ])
    func idIsMadeFromText(markdown: String, html: String) {
        #expect(render(markdown) == html)
    }

    @Test
    func repeatedHeadingsHaveDifferentIDs() {
        let ids = ArticleHeading.headings(in: render("## 感想\n\n## 感想\n\n## 感想 2\n\n## 感想")).map(\.id)
        #expect(ids == ["感想", "感想-2", "感想-2-2", "感想-3"])
    }

    @Test
    func footnoteNumberIsNotPartOfHeading() {
        let headings = ArticleHeading.headings(in: render("## 見出し[^a]\n\n[^a]: 注"))
        #expect(headings == [ArticleHeading(level: 2, id: "見出し", text: "見出し")])
    }

    @Test
    func headingsInCodeAreLeftAsIs() {
        #expect(render("```\n<h2>a</h2>\n```") == "<pre><code>&lt;h2&gt;a&lt;/h2&gt;\n</code></pre>")
    }

    @Test
    func tableOfContentsNestsLevel3UnderLevel2() throws {
        let contents = try #require(TableOfContents(articleHTML: render("## A\n\n### [B](https://example.com)\n\n## C")))
        #expect(contents.html.contains(##"<li><a href="#a">A</a><ul><li><a href="#b">B</a></li></ul></li><li><a href="#c">C</a></li>"##))
    }

    @Test
    func tableOfContentsIsFlatWithoutLevel2() throws {
        let contents = try #require(TableOfContents(articleHTML: render("### A\n\n### B\n\n### C")))
        #expect(contents.html.components(separatedBy: "<ul").count == 2)
    }

    @Test
    func shortArticleHasNoTableOfContents() {
        #expect(TableOfContents(articleHTML: render("## A\n\n## B")) == nil)
    }

    private func render(_ markdown: String) -> String {
        FootnoteArticleRenderer(markdown: markdown, removeTitleFromBody: false).body
    }
}
