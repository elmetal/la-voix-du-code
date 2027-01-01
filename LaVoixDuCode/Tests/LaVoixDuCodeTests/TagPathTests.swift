import Testing
@testable import LaVoixDuCode

struct TagPathTests {
    @Test(arguments: [
        ("SwiftUI", "tags/swiftui"),
        ("WWDC26", "tags/wwdc26"),
        ("iOSDC", "tags/iosdc"),
        ("GitHub Actions", "tags/github-actions"),
    ])
    func uppercaseLettersAreNotSplit(tag: String, path: String) {
        #expect(tagPath(tag) == path)
    }
}
