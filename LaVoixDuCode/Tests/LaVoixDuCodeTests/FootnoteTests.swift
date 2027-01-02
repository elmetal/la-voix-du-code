import Testing
@testable import LaVoixDuCode

struct FootnoteTests {
    @Test
    func referenceAndBackLinkPointToEachOther() {
        let body = render("本文[^a]\n\n[^a]: 注")

        #expect(body.contains(##"本文<sup id="fnref-a"><a href="#fn-a" aria-label="脚注1">1</a></sup>"##))
        #expect(body.contains(##"<li id="fn-a">注 <a href="#fnref-a" aria-label="脚注1の参照元へ戻る">&#8617;&#xFE0E;</a></li>"##))
    }

    @Test
    func footnotesAreNumberedInOrderOfAppearance() throws {
        let body = render("最初[^b]、次[^a]\n\n[^a]: 注A\n[^b]: 注B")

        #expect(body.contains(##"href="#fn-b" aria-label="脚注1">1</a>"##))
        #expect(body.contains(##"href="#fn-a" aria-label="脚注2">2</a>"##))

        let first = try #require(body.range(of: #"<li id="fn-b">"#))
        let second = try #require(body.range(of: #"<li id="fn-a">"#))
        #expect(first.lowerBound < second.lowerBound)
    }

    @Test
    func everyReferenceHasItsOwnBackLink() {
        let body = render("一度目[^a]、二度目[^a]\n\n[^a]: 注")

        for id in ["fnref-a", "fnref-a.2"] {
            #expect(body.components(separatedBy: #"<sup id="\#(id)">"#).count == 2)
            #expect(body.components(separatedBy: ##"<a href="#\##(id)""##).count == 2)
        }
        #expect(body.contains("脚注1の2番目の参照元へ戻る"))
    }

    @Test(arguments: [
        ("`[^a]`", "<code>[^a]</code>"),
        ("```swift\n[^a]\n```", "<code class=\"language-swift\">[^a]\n</code>"),
        ("```\n[^a]: 例\n```", "<code>[^a]: 例\n</code>"),
        ("~~~\n```\n[^a]: 例\n~~~", "<code>```\n[^a]: 例\n</code>"),
    ])
    func codeIsLeftAsIs(code: String, html: String) {
        let body = render("本文[^a]\n\n\(code)\n\n[^a]: 注")

        #expect(body.contains(html))
        #expect(body.components(separatedBy: "<sup").count == 2)
        #expect(body.contains(#"<li id="fn-a">注 "#))
    }

    @Test
    func referencesAreRemovedFromTitleDescriptionAndAltText() {
        let renderer = FootnoteArticleRenderer(
            markdown: "# 題[^a]\n\n概要[^a]\n\n![画像[^a]](a.png)\n\n[^a]: 注",
            removeTitleFromBody: true
        )

        #expect(renderer.title == "題")
        #expect(renderer.description == "概要")
        #expect(renderer.body.contains(#"alt="画像""#))
        #expect(renderer.body.contains("<h1>") == false)
    }

    @Test
    func undefinedReferenceIsLeftAsIs() {
        #expect(render("本文[^a]") == "<p>本文[^a]</p>")
    }

    @Test
    func unreferencedFootnoteHasNoBackLink() {
        #expect(render("本文\n\n[^a]: 注").contains(#"<li id="fn-a">注</li>"#))
    }

    private func render(_ markdown: String) -> String {
        FootnoteArticleRenderer(markdown: markdown, removeTitleFromBody: true).body
    }
}
