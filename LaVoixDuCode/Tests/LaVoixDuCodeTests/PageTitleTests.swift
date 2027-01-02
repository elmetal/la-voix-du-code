import Testing
@testable import LaVoixDuCode

@MainActor
struct PageTitleTests {
    @Test
    func homeTitleIsSiteName() {
        #expect(Home().title == Blog().name)
    }

    @Test
    func listPagesHaveDistinctTitles() {
        #expect(TaggedPosts(tag: "Swift").title == "Swiftの記事")
        #expect(Tags().title == "タグの一覧")
        #expect(AllPosts().title == "すべての記事")
    }

    @Test
    func notFoundPageHasTitleAndDescription() {
        #expect(Blog().errorPage.title == "ページが見つかりません")
        #expect(Blog().errorPage.description.isEmpty == false)
    }

    @Test
    func suffixIsRemovedOnlyWhenTitleIsSiteName() {
        let home = "<title>La voix du code | La voix du code</title>"
        let article = "<title>Swift | La voix du code</title>"

        #expect(removingSuffix(from: home) == "<title>La voix du code</title>")
        #expect(removingSuffix(from: article) == article)
    }

    private func removingSuffix(from html: String) -> String {
        PublishedHomeTitle.removingSuffix(
            from: html,
            siteName: "La voix du code",
            titleSuffix: " | La voix du code"
        )
    }
}
