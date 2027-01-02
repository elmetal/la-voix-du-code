import Foundation
import Testing
@testable import LaVoixDuCode

struct CopyrightYearTests {
    @Test(arguments: [
        ("2026-12-31T14:59:59Z", 2026),
        ("2026-12-31T15:00:00Z", 2027),
    ])
    func yearChangesAtMidnightInJapan(time: String, year: Int) throws {
        #expect(try Date(time, strategy: .iso8601).copyrightYear == year)
    }
}
