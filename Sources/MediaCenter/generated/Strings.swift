// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

import Foundation

// swiftlint:disable superfluous_disable_command file_length implicit_return prefer_self_in_static_references

// MARK: - Strings

// swiftlint:disable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:disable nesting type_body_length type_name vertical_whitespace_opening_braces
public enum L10n {
  /// Add
  public static let add = L10n.tr("Localizable", "add", fallback: "Add")
  /// Add Show
  public static let addShow = L10n.tr("Localizable", "add_show", fallback: "Add Show")
  /// Couldn't Add Show
  public static let addShowFailed = L10n.tr("Localizable", "add_show_failed", fallback: "Couldn't Add Show")
  /// Paste the RSS feed URL of a podcast.
  public static let addShowMessage = L10n.tr("Localizable", "add_show_message", fallback: "Paste the RSS feed URL of a podcast.")
  /// Cancel
  public static let cancel = L10n.tr("Localizable", "cancel", fallback: "Cancel")
  /// Clear
  public static let clear = L10n.tr("Localizable", "clear", fallback: "Clear")
  /// Done
  public static let done = L10n.tr("Localizable", "done", fallback: "Done")
  /// Feed URL
  public static let feedUrlPlaceholder = L10n.tr("Localizable", "feed_url_placeholder", fallback: "Feed URL")
  /// That isn't a web address.
  public static let invalidFeedUrl = L10n.tr("Localizable", "invalid_feed_url", fallback: "That isn't a web address.")
  /// Library
  public static let libraryTitle = L10n.tr("Localizable", "library_title", fallback: "Library")
  /// Loading
  public static let loading = L10n.tr("Localizable", "loading", fallback: "Loading")
  /// Next Episode
  public static let nextEpisode = L10n.tr("Localizable", "next_episode", fallback: "Next Episode")
  /// No Episodes
  public static let noEpisodes = L10n.tr("Localizable", "no_episodes", fallback: "No Episodes")
  /// Now Playing
  public static let nowPlaying = L10n.tr("Localizable", "now_playing", fallback: "Now Playing")
  /// Pause
  public static let pause = L10n.tr("Localizable", "pause", fallback: "Pause")
  /// Play
  public static let play = L10n.tr("Localizable", "play", fallback: "Play")
  /// Play Last
  public static let playLast = L10n.tr("Localizable", "play_last", fallback: "Play Last")
  /// Play Next
  public static let playNext = L10n.tr("Localizable", "play_next", fallback: "Play Next")
  /// Couldn't play this episode.
  public static let playbackFailed = L10n.tr("Localizable", "playback_failed", fallback: "Couldn't play this episode.")
  /// Swipe right on an episode, or touch and hold it, to play it next or last.
  public static let queueEmptyMessage = L10n.tr("Localizable", "queue_empty_message", fallback: "Swipe right on an episode, or touch and hold it, to play it next or last.")
  /// Nothing Up Next
  public static let queueEmptyTitle = L10n.tr("Localizable", "queue_empty_title", fallback: "Nothing Up Next")
  /// In Up Next
  public static let queued = L10n.tr("Localizable", "queued", fallback: "In Up Next")
  /// Remove from Up Next
  public static let removeFromUpNext = L10n.tr("Localizable", "remove_from_up_next", fallback: "Remove from Up Next")
  /// Try Again
  public static let retry = L10n.tr("Localizable", "retry", fallback: "Try Again")
  /// Couldn't load this show.
  public static let showFailed = L10n.tr("Localizable", "show_failed", fallback: "Couldn't load this show.")
  /// Loading…
  public static let showLoading = L10n.tr("Localizable", "show_loading", fallback: "Loading…")
  /// Up Next
  public static let upNext = L10n.tr("Localizable", "up_next", fallback: "Up Next")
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
