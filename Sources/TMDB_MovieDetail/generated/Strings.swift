// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

import Foundation

// swiftlint:disable superfluous_disable_command file_length implicit_return prefer_self_in_static_references

// MARK: - Strings

// swiftlint:disable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:disable nesting type_body_length type_name vertical_whitespace_opening_braces
public enum L10n {
  ///  · 
  public static let articleReviewDetailsSeparator = L10n.tr("Localizable", "article_review_details_separator", fallback: " · ")
  /// Looking for written reviews...
  public static let articleReviewLoading = L10n.tr("Localizable", "article_review_loading", fallback: "Looking for written reviews...")
  /// Opens the review in your browser.
  public static let articleReviewOpenHint = L10n.tr("Localizable", "article_review_open_hint", fallback: "Opens the review in your browser.")
  /// Written Reviews
  public static let articleReviewSectionTitle = L10n.tr("Localizable", "article_review_section_title", fallback: "Written Reviews")
  /// Couldn't load cast & crew
  public static let castLoadFailed = L10n.tr("Localizable", "cast_load_failed", fallback: "Couldn't load cast & crew")
  /// Cast
  public static let castSectionTitle = L10n.tr("Localizable", "cast_section_title", fallback: "Cast")
  /// Crew
  public static let crewSectionTitle = L10n.tr("Localizable", "crew_section_title", fallback: "Crew")
  /// Couldn't load movie details
  public static let detailLoadFailed = L10n.tr("Localizable", "detail_load_failed", fallback: "Couldn't load movie details")
  /// Checking your Jellyfin library...
  public static let jellyfinCheckingLibrary = L10n.tr("Localizable", "jellyfin_checking_library", fallback: "Checking your Jellyfin library...")
  /// %@ in
  public static func jellyfinElapsedFormat(_ p1: Any) -> String {
    return L10n.tr("Localizable", "jellyfin_elapsed_format", String(describing: p1), fallback: "%@ in")
  }
  /// Couldn't check your Jellyfin library
  public static let jellyfinLoadFailed = L10n.tr("Localizable", "jellyfin_load_failed", fallback: "Couldn't check your Jellyfin library")
  /// Open
  public static let jellyfinOpen = L10n.tr("Localizable", "jellyfin_open", fallback: "Open")
  /// Open this movie's page in Swiftfin without starting playback.
  public static let jellyfinOpenHint = L10n.tr("Localizable", "jellyfin_open_hint", fallback: "Open this movie's page in Swiftfin without starting playback.")
  /// Opening movie pages in Swiftfin is unavailable in this build.
  public static let jellyfinOpenUnavailable = L10n.tr("Localizable", "jellyfin_open_unavailable", fallback: "Opening movie pages in Swiftfin is unavailable in this build.")
  /// Play
  public static let jellyfinPlay = L10n.tr("Localizable", "jellyfin_play", fallback: "Play")
  /// %@ left
  public static func jellyfinRemainingFormat(_ p1: Any) -> String {
    return L10n.tr("Localizable", "jellyfin_remaining_format", String(describing: p1), fallback: "%@ left")
  }
  /// Resume from %@.
  public static func jellyfinResumeHint(_ p1: Any) -> String {
    return L10n.tr("Localizable", "jellyfin_resume_hint", String(describing: p1), fallback: "Resume from %@.")
  }
  /// On Jellyfin
  public static let jellyfinSectionTitle = L10n.tr("Localizable", "jellyfin_section_title", fallback: "On Jellyfin")
  /// Watched
  public static let jellyfinWatched = L10n.tr("Localizable", "jellyfin_watched", fallback: "Watched")
  /// %d%% watched • %@
  public static func jellyfinWatchedProgressFormat(_ p1: Int, _ p2: Any) -> String {
    return L10n.tr("Localizable", "jellyfin_watched_progress_format", p1, String(describing: p2), fallback: "%d%% watched • %@")
  }
  /// Keywords
  public static let keywordsTitle = L10n.tr("Localizable", "keywords_title", fallback: "Keywords")
  /// Locations
  public static let locationsTitle = L10n.tr("Localizable", "locations_title", fallback: "Locations")
  /// %@ minutes
  public static func minutesFormat(_ p1: Any) -> String {
    return L10n.tr("Localizable", "minutes_format", String(describing: p1), fallback: "%@ minutes")
  }
  /// Overview:
  public static let overviewTitle = L10n.tr("Localizable", "overview_title", fallback: "Overview:")
  /// Photos
  public static let photosSectionTitle = L10n.tr("Localizable", "photos_section_title", fallback: "Photos")
  /// Checking your Plex library...
  public static let plexCheckingLibrary = L10n.tr("Localizable", "plex_checking_library", fallback: "Checking your Plex library...")
  /// %@ in
  public static func plexElapsedFormat(_ p1: Any) -> String {
    return L10n.tr("Localizable", "plex_elapsed_format", String(describing: p1), fallback: "%@ in")
  }
  /// Play
  public static let plexPlay = L10n.tr("Localizable", "plex_play", fallback: "Play")
  /// %@ left
  public static func plexRemainingFormat(_ p1: Any) -> String {
    return L10n.tr("Localizable", "plex_remaining_format", String(describing: p1), fallback: "%@ left")
  }
  /// Resume from %@.
  public static func plexResumeHint(_ p1: Any) -> String {
    return L10n.tr("Localizable", "plex_resume_hint", String(describing: p1), fallback: "Resume from %@.")
  }
  /// On Plex
  public static let plexSectionTitle = L10n.tr("Localizable", "plex_section_title", fallback: "On Plex")
  /// Watched
  public static let plexWatched = L10n.tr("Localizable", "plex_watched", fallback: "Watched")
  /// %d%% watched • %@
  public static func plexWatchedProgressFormat(_ p1: Int, _ p2: Any) -> String {
    return L10n.tr("Localizable", "plex_watched_progress_format", p1, String(describing: p2), fallback: "%d%% watched • %@")
  }
  /// Looking for IGN's review...
  public static let podcastReviewLoading = L10n.tr("Localizable", "podcast_review_loading", fallback: "Looking for IGN's review...")
  /// IGN Review
  public static let podcastReviewSectionTitle = L10n.tr("Localizable", "podcast_review_section_title", fallback: "IGN Review")
  /// Open Pokédex
  public static let pokedexOpen = L10n.tr("Localizable", "pokedex_open", fallback: "Open Pokédex")
  /// Pokédex
  public static let pokedexTitle = L10n.tr("Localizable", "pokedex_title", fallback: "Pokédex")
  /// %@ ratings
  public static func ratingsFormat(_ p1: Any) -> String {
    return L10n.tr("Localizable", "ratings_format", String(describing: p1), fallback: "%@ ratings")
  }
  /// Less
  public static let readLess = L10n.tr("Localizable", "read_less", fallback: "Less")
  /// Read more
  public static let readMore = L10n.tr("Localizable", "read_more", fallback: "Read more")
  /// Try Again
  public static let retryButtonTitle = L10n.tr("Localizable", "retry_button_title", fallback: "Try Again")
  /// See all
  public static let seeAll = L10n.tr("Localizable", "see_all", fallback: "See all")
  /// •
  public static let separator = L10n.tr("Localizable", "separator", fallback: "•")
  /// Server
  public static let serverSectionTitle = L10n.tr("Localizable", "server_section_title", fallback: "Server")
  /// Couldn't load the soundtrack
  public static let soundtrackLoadFailed = L10n.tr("Localizable", "soundtrack_load_failed", fallback: "Couldn't load the soundtrack")
  /// Couldn't load where to watch
  public static let watchProvidersLoadFailed = L10n.tr("Localizable", "watch_providers_load_failed", fallback: "Couldn't load where to watch")
}
// swiftlint:enable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:enable nesting type_body_length type_name vertical_whitespace_opening_braces

// MARK: - Implementation Details

extension L10n {
  private static func tr(_ table: String, _ key: String, _ args: CVarArg..., fallback value: String) -> String {
    let format = BundleToken.bundle.localizedString(forKey: key, value: value, table: table)
    return String(format: format, locale: Locale.current, arguments: args)
  }
}

// swiftlint:disable convenience_type
private final class BundleToken {
  static let bundle: Bundle = {
    #if SWIFT_PACKAGE
    return Bundle.module
    #else
    return Bundle(for: BundleToken.self)
    #endif
  }()
}
// swiftlint:enable convenience_type
