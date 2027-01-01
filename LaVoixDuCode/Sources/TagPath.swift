import Ignite

extension ArticleLoader {
    /// Every tag used by the site's articles, without duplicates.
    var allTags: [String] {
        Set(all.compactMap(\.tags).flatMap(\.self)).sorted()
    }
}

/// The path of a tag's page, relative to the site root.
///
/// Ignite's `convertedToSlug()` splits before every uppercase letter, turning "SwiftUI" into
/// "swift-u-i", so lowercase the tag first to get "swiftui".
func tagPath(_ tag: String) -> String {
    "tags/\(tag.lowercased().convertedToSlug())"
}
