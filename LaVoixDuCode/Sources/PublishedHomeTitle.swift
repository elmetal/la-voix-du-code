import Foundation

/// Removes the title suffix from the home page, whose title is already the site's name.
///
/// Ignite appends `titleSuffix` to every page and has no way to turn it off for a single page.
enum PublishedHomeTitle {
    static func fix(in buildDirectory: String, siteName: String, titleSuffix: String) throws {
        let fileURL = URL(fileURLWithPath: buildDirectory).appendingPathComponent("index.html")
        let html = try String(contentsOf: fileURL, encoding: .utf8)

        try removingSuffix(from: html, siteName: siteName, titleSuffix: titleSuffix)
            .write(to: fileURL, atomically: true, encoding: .utf8)
    }

    static func removingSuffix(from html: String, siteName: String, titleSuffix: String) -> String {
        html.replacingOccurrences(
            of: "<title>\(siteName)\(titleSuffix)</title>",
            with: "<title>\(siteName)</title>"
        )
    }
}
