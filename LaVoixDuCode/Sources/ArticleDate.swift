import Foundation
import Ignite

extension Article {
    /// The publication date as shown across the site, e.g. 2026/09/15.
    var formattedDate: String {
        date.formatted(Date.FormatStyle().year(.defaultDigits).month(.twoDigits).day(.twoDigits).locale(Locale(identifier: "ja_JP")))
    }
}
