import Testing
@testable import LaVoixDuCode

struct BlockquoteTests {
    @Test
    func quoteIsIndentedWithLine() {
        #expect(render("> 一段落目\n>\n> 二段落目") == #"<blockquote class="border-start border-3 ps-3"><p>一段落目</p><p class="mb-0">二段落目</p></blockquote>"#)
    }

    @Test
    func codeIsLeftAsIs() {
        #expect(render("`<blockquote>`") == "<p><code>&lt;blockquote&gt;</code></p>")
    }

    private func render(_ markdown: String) -> String {
        FootnoteArticleRenderer(markdown: markdown, removeTitleFromBody: true).body
    }
}
