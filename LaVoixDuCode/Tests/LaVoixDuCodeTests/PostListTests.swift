import Foundation
import Testing
@testable import LaVoixDuCode

struct PostListTests {
    @Test
    func tagsAreSortedByCountThenName() {
        let counts = TagCount.counting([["Swift", "iOSDC"], ["Swift", "Blog"], ["Testing", "iOSDC"]])

        #expect(counts == [
            TagCount(name: "iOSDC", count: 2),
            TagCount(name: "Swift", count: 2),
            TagCount(name: "Blog", count: 1),
            TagCount(name: "Testing", count: 1),
        ])
    }

    @Test
    func tagRepeatedInAnArticleIsCountedOnce() {
        #expect(TagCount.counting([["Swift", "Swift"]]) == [TagCount(name: "Swift", count: 1)])
    }

    @Test(arguments: [
        ("2025-12-31T23:59:59Z", 2025),
        ("2026-01-01T00:00:00Z", 2026),
    ])
    func yearIsInGMT(date: String, year: Int) throws {
        #expect(try Date(date, strategy: .iso8601).publishedYear == year)
    }
}
