import Foundation

/// Lets the syntax highlighter recognize function names in any language.
///
/// Prism only expects ASCII, so it would color `func 記事が更新される()` up to the first Japanese character.
enum PublishedSwiftGrammar {
    private static let patch = #"""

    Prism.languages.swift["function-definition"].pattern = /(\bfunc\s+)[\p{L}\p{N}_]+/u;

    """#

    static func fix(in buildDirectory: String) throws {
        let fileURL = URL(fileURLWithPath: buildDirectory).appendingPathComponent("js/syntax-highlighting.js")
        let script = try String(contentsOf: fileURL, encoding: .utf8)

        try (script + patch).write(to: fileURL, atomically: true, encoding: .utf8)
    }
}
