import Foundation

/// A tag and the number of articles it is attached to.
struct TagCount: Equatable {
    let name: String
    let count: Int

    /// Counts the tags of each article. The most used tags come first, then alphabetically.
    static func counting(_ tagsOfArticles: [[String]]) -> [TagCount] {
        Dictionary(grouping: tagsOfArticles.flatMap { Set($0) }, by: \.self)
            .map { TagCount(name: $0.key, count: $0.value.count) }
            .sorted { ($1.count, $0.name.lowercased()) < ($0.count, $1.name.lowercased()) }
    }
}
