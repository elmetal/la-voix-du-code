import Foundation
import Ignite

extension Date {
    /// The year of a front matter date, in GMT like `formattedDate`.
    var publishedYear: Int {
        year(in: .gmt)
    }

    /// The year for the copyright notice, in Japan time.
    /// It comes from the time of the build, so it must not depend on the settings of the build machine.
    var copyrightYear: Int {
        year(in: TimeZone(identifier: "Asia/Tokyo")!)
    }

    private func year(in timeZone: TimeZone) -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar.component(.year, from: self)
    }
}

extension Article {
    /// The publication date as shown across the site, e.g. 2026/09/15.
    /// Ignite reads front matter dates as GMT, so they are formatted in GMT too.
    var formattedDate: String {
        date.formatted(Date.FormatStyle(timeZone: .gmt).year(.defaultDigits).month(.twoDigits).day(.twoDigits).locale(Locale(identifier: "ja_JP")))
    }
}
