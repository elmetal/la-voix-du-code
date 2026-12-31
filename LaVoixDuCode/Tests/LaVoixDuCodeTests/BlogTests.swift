import Testing
@testable import LaVoixDuCode

struct BlogTests {
    @Test
    func urlHasNoTrailingSlash() {
        #expect(
            Blog().url.absoluteString.hasSuffix("/") == false,
            "Ignite appends \"/path\" to the URL when generating sitemap.xml and robots.txt, so a trailing slash results in \"//path\"."
        )
    }
}
