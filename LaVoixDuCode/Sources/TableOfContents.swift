/// Links to the headings of an article, for articles with enough of them.
struct TableOfContents {
    static let minimumHeadingCount = 3

    private let sections: [(heading: ArticleHeading, children: [ArticleHeading])]

    init?(articleHTML: String) {
        let headings = ArticleHeading.headings(in: articleHTML)

        guard headings.count >= Self.minimumHeadingCount, let topLevel = headings.map(\.level).min() else {
            return nil
        }

        var sections: [(heading: ArticleHeading, children: [ArticleHeading])] = []

        for heading in headings {
            if heading.level == topLevel || sections.isEmpty {
                sections.append((heading, []))
            } else {
                sections[sections.endIndex - 1].children.append(heading)
            }
        }

        self.sections = sections
    }

    var html: String {
        let items = sections.map { section in
            let children = section.children.map { "<li>\(link(to: $0))</li>" }
            let list = children.isEmpty ? "" : "<ul>\(children.joined())</ul>"
            return "<li>\(link(to: section.heading))\(list)</li>"
        }

        return """
        <nav class="mb-4" aria-labelledby="toc-title">\
        <p id="toc-title" class="fw-bold mb-2">目次</p>\
        <ul class="mb-0">\(items.joined())</ul>\
        </nav>
        """
    }

    private func link(to heading: ArticleHeading) -> String {
        ##"<a href="#\##(heading.id)">\##(heading.text)</a>"##
    }
}
