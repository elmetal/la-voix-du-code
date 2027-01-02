import Foundation
import Ignite

struct FootnoteArticleRenderer: ArticleRenderer {
    let title: String
    let description: String
    let body: String
    let removeTitleFromBody: Bool

    init(markdown: String, removeTitleFromBody: Bool) {
        self.removeTitleFromBody = removeTitleFromBody

        let processed = Self.extractFootnotes(from: markdown)
        let markdownWithMarkers = Self.markFootnoteReferences(
            in: processed.markdown,
            definitions: processed.definitions
        )

        // Ignite removes the first heading whatever its level, so the title is removed here instead.
        let parser = MarkdownToHTML(
            markdown: markdownWithMarkers,
            removeTitleFromBody: false
        )

        title = Self.removeMarkers(from: parser.title)
        description = Self.removeMarkers(from: parser.description)

        let articleBody = removeTitleFromBody
            ? Self.removeTitle(parser.title, from: parser.body)
            : parser.body

        let rendered = Self.renderFootnoteReferences(in: articleBody, definitions: processed.definitions)
        // Code is escaped first so that headings inside it aren't mistaken for real ones.
        let html = ArticleHeading.addIDs(to: Self.escapeCode(in: rendered.html))
            + Self.escapeCode(in: Self.renderFootnotes(rendered.footnotes))
        body = Self.styleBlockquotes(in: Self.makeTablesResponsive(in: html))
    }

    /// Removes the title only when it was written as a level 1 heading.
    private static func removeTitle(_ title: String, from html: String) -> String {
        guard title.isEmpty == false, let range = html.range(of: "<h1>\(title)</h1>") else {
            return html
        }

        return html.replacingCharacters(in: range, with: "")
    }

    /// Escapes the contents of code elements, which Ignite outputs as is.
    /// Without this, browsers treat Swift generics such as `<State>` as HTML tags.
    private static func escapeCode(in html: String) -> String {
        html.replacing(#/(<code(?: class="[^"]*")?>)(.*?)(<\/code>)/#.dotMatchesNewlines()) { match in
            let code = match.2
                .replacingOccurrences(of: "&", with: "&amp;")
                .replacingOccurrences(of: "<", with: "&lt;")
                .replacingOccurrences(of: ">", with: "&gt;")

            return "\(match.1)\(code)\(match.3)"
        }
    }

    /// Lets wide tables scroll by themselves instead of widening the whole page.
    private static func makeTablesResponsive(in html: String) -> String {
        html.replacing(#/<table class="table">.*?<\/table>/#.dotMatchesNewlines()) { match in
            #"<div class="table-responsive">\#(match.0)</div>"#
        }
    }

    /// Indents quotes and draws a line beside them, as Bootstrap shows them like any other paragraph.
    private static func styleBlockquotes(in html: String) -> String {
        html
            .replacing("<blockquote>", with: #"<blockquote class="border-start border-3 ps-3">"#)
            // Without this, the line would extend below the last paragraph.
            .replacing(#/<p>((?:(?!<\/?p>).)*)<\/p><\/blockquote>/#.dotMatchesNewlines()) { match in
                #"<p class="mb-0">\#(match.1)</p></blockquote>"#
            }
    }

    private static func extractFootnotes(from markdown: String) -> (markdown: String, definitions: [FootnoteDefinition]) {
        var bodyLines: [String] = []
        var definitions: [FootnoteDefinition] = []
        var currentDefinition: FootnoteDefinition?
        var openFence: Substring?

        for line in markdown.split(separator: "\n", omittingEmptySubsequences: false).map(String.init) {
            if let fence = openFence {
                // Lines in a fenced code block are never definitions.
                if let match = line.firstMatch(of: #/^ {0,3}(`{3,}|~{3,})\s*$/#), match.1.hasPrefix(fence) {
                    openFence = nil
                }

                bodyLines.append(line)
            } else if let match = line.firstMatch(of: #/^\[\^([A-Za-z0-9_-]+)\]:\s?(.*)$/#) {
                if let currentDefinition {
                    definitions.append(currentDefinition)
                }

                currentDefinition = FootnoteDefinition(
                    id: String(match.1),
                    markdown: String(match.2)
                )
            } else if var definition = currentDefinition, line.first?.isWhitespace == true {
                definition.markdown += "\n" + line.trimmingCharacters(in: .whitespaces)
                currentDefinition = definition
            } else {
                if let definition = currentDefinition {
                    definitions.append(definition)
                    currentDefinition = nil
                }

                openFence = line.firstMatch(of: #/^ {0,3}(`{3,}(?=[^`]*$)|~{3,})/#)?.1
                bodyLines.append(line)
            }
        }

        if let currentDefinition {
            definitions.append(currentDefinition)
        }

        return (bodyLines.joined(separator: "\n"), definitions)
    }

    /// Replaces references with markers that pass through the Markdown parser untouched.
    ///
    /// Whether a reference is inside code is only known once the Markdown has been parsed,
    /// so `renderFootnoteReferences` decides what to do with each marker.
    private static func markFootnoteReferences(
        in markdown: String,
        definitions: [FootnoteDefinition]
    ) -> String {
        let ids = Set(definitions.map(\.id))

        return markdown.replacing(#/\[\^([A-Za-z0-9_-]+)\]/#) { match in
            ids.contains(String(match.1)) ? "\u{E000}\(match.1)\u{E001}" : String(match.0)
        }
    }

    private static func removeMarkers(from text: String) -> String {
        text.replacing(#/\u{E000}[A-Za-z0-9_-]+\u{E001}/#, with: "")
    }

    /// Turns markers into links, numbering the footnotes in the order they are first referenced.
    private static func renderFootnoteReferences(
        in html: String,
        definitions: [FootnoteDefinition]
    ) -> (html: String, footnotes: [Footnote]) {
        var footnotes: [Footnote] = []

        // Code and tags are matched first so that markers inside them aren't turned into links.
        let pattern = #/(<code\b[^>]*>.*?<\/code>)|(<\/?[A-Za-z][^>]*>)|\u{E000}([A-Za-z0-9_-]+)\u{E001}/#
            .dotMatchesNewlines()

        let renderedHTML = html.replacing(pattern) { match in
            if let code = match.1 {
                return code.replacing(#/\u{E000}([A-Za-z0-9_-]+)\u{E001}/#) { "[^\($0.1)]" }
            }

            if let tag = match.2 {
                return Substring(removeMarkers(from: String(tag)))
            }

            guard let id = match.3, let definition = definitions.first(where: { $0.id == id }) else {
                return match.0
            }

            let index = footnotes.firstIndex { $0.definition.id == id } ?? footnotes.endIndex
            if index == footnotes.endIndex {
                footnotes.append(Footnote(definition: definition))
            }
            footnotes[index].referenceCount += 1

            let number = index + 1
            let referenceID = footnotes[index].referenceID(footnotes[index].referenceCount)
            return ##"<sup id="\##(referenceID)"><a href="#fn-\##(id)" aria-label="脚注\##(number)">\##(number)</a></sup>"##
        }

        // Keep footnotes that are never referenced, rather than silently dropping their text.
        let referencedIDs = Set(footnotes.map(\.definition.id))
        let unreferenced = definitions.filter { referencedIDs.contains($0.id) == false }

        return (renderedHTML, footnotes + unreferenced.map { Footnote(definition: $0) })
    }

    private static func renderFootnotes(_ footnotes: [Footnote]) -> String {
        guard footnotes.isEmpty == false else {
            return ""
        }

        let items = footnotes.enumerated().map { index, footnote in
            let html = renderMarkdownFragment(footnote.definition.markdown)
            let backLinks = (0..<footnote.referenceCount).map { offset in
                renderBackLink(to: footnote, number: index + 1, occurrence: offset + 1)
            }

            return #"<li id="fn-\#(footnote.definition.id)">\#(([html] + backLinks).joined(separator: " "))</li>"#
        }

        return #"<section class="footnotes"><hr /><ol>\#(items.joined())</ol></section>"#
    }

    private static func renderBackLink(to footnote: Footnote, number: Int, occurrence: Int) -> String {
        let isOnlyReference = footnote.referenceCount == 1
        let label = isOnlyReference ? "脚注\(number)の参照元へ戻る" : "脚注\(number)の\(occurrence)番目の参照元へ戻る"
        let suffix = isOnlyReference ? "" : "<sup>\(occurrence)</sup>"

        // U+FE0E keeps the arrow from being displayed as an emoji.
        return ##"<a href="#\##(footnote.referenceID(occurrence))" aria-label="\##(label)">&#8617;&#xFE0E;\##(suffix)</a>"##
    }

    private static func renderMarkdownFragment(_ markdown: String) -> String {
        let parser = MarkdownToHTML(markdown: markdown, removeTitleFromBody: true)
        let body = parser.body

        if body.hasPrefix("<p>"), body.hasSuffix("</p>"), body.contains("</p><p>") == false {
            return String(body.dropFirst(3).dropLast(4))
        } else {
            return body
        }
    }
}

private struct FootnoteDefinition {
    let id: String
    var markdown: String
}

private struct Footnote {
    let definition: FootnoteDefinition
    var referenceCount = 0

    /// The `id` of the nth reference to this footnote, counting from 1.
    /// Footnote IDs can't contain a period, so these never collide with each other.
    func referenceID(_ occurrence: Int) -> String {
        occurrence == 1 ? "fnref-\(definition.id)" : "fnref-\(definition.id).\(occurrence)"
    }
}
