import Foundation

/// A heading in the HTML of an article, which can be linked to by its `id`.
struct ArticleHeading: Equatable {
    let level: Int
    let id: String
    /// The heading without its tags. Characters are escaped as they are in the article.
    let text: String

    /// Gives every heading an `id` made from its text.
    static func addIDs(to html: String) -> String {
        var usedIDs: Set<String> = []

        return html.replacing(#/<h([1-6])>(.*?)<\/h\1>/#.dotMatchesNewlines()) { match in
            let base = slug(from: plainText(from: match.2))
            var id = base
            var count = 1

            while usedIDs.insert(id).inserted == false {
                count += 1
                id = "\(base)-\(count)"
            }

            return #"<h\#(match.1) id="\#(id)">\#(match.2)</h\#(match.1)>"#
        }
    }

    /// The level 2 and 3 headings that have an `id`, in order of appearance.
    static func headings(in html: String) -> [ArticleHeading] {
        html.matches(of: #/<h([23]) id="([^"]*)">(.*?)<\/h\1>/#.dotMatchesNewlines()).compactMap { match in
            Int(match.1).map {
                ArticleHeading(level: $0, id: String(match.2), text: plainText(from: match.3))
            }
        }
    }

    /// Keeps letters in any language, like the anchors on GitHub.
    private static func slug(from text: String) -> String {
        let characters = text
            .replacing(#/&#?[A-Za-z0-9]+;/#, with: "")
            .lowercased()
            .compactMap { character -> Character? in
                if character.isWhitespace { return "-" }
                return character.isLetter || character.isNumber || "-_".contains(character) ? character : nil
            }

        return characters.isEmpty ? "section" : String(characters)
    }

    private static func plainText(from html: Substring) -> String {
        html
            .replacing(#/<sup id="fnref-.*?<\/sup>/#, with: "")
            .replacing(#/<\/?[A-Za-z][^>]*>/#, with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
