import Foundation

public extension DateFormatter {
    /// Parses TMDB's `yyyy-MM-dd` dates (`release_date`, `first_air_date`).
    static let tmdbDate: DateFormatter = {
        let formatter = DateFormatter()
        // Fixed-format dates must not follow the user's calendar or region settings.
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}
