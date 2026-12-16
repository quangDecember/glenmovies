// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

import Foundation

// swiftlint:disable superfluous_disable_command file_length implicit_return prefer_self_in_static_references

// MARK: - Strings

// swiftlint:disable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:disable nesting type_body_length type_name vertical_whitespace_opening_braces
public enum L10n {
  /// Localizable.strings
  ///   everythingclient
  /// 
  ///   Created by Quang on 2024-09-30.
  public static let playingLoading = L10n.tr("Localizable", "playing_loading", fallback: "Loading...")
  public enum DetailAccount {
    /// Cancel
    public static let cancel = L10n.tr("Localizable", "detail_account.cancel", fallback: "Cancel")
    /// TMDB Account
    public static let errorTitle = L10n.tr("Localizable", "detail_account.error_title", fallback: "TMDB Account")
    /// Favorite
    public static let favorite = L10n.tr("Localizable", "detail_account.favorite", fallback: "Favorite")
    /// Couldn’t load your favorite and watchlist status.
    public static let loadFailed = L10n.tr("Localizable", "detail_account.load_failed", fallback: "Couldn’t load your favorite and watchlist status.")
    /// OK
    public static let ok = L10n.tr("Localizable", "detail_account.ok", fallback: "OK")
    /// Retry
    public static let retry = L10n.tr("Localizable", "detail_account.retry", fallback: "Retry")
    /// Sign In
    public static let signIn = L10n.tr("Localizable", "detail_account.sign_in", fallback: "Sign In")
    /// Couldn’t sign in to TMDB. Please try again.
    public static let signInFailed = L10n.tr("Localizable", "detail_account.sign_in_failed", fallback: "Couldn’t sign in to TMDB. Please try again.")
    /// Sign in to manage your favorites and watchlist.
    public static let signInMessage = L10n.tr("Localizable", "detail_account.sign_in_message", fallback: "Sign in to manage your favorites and watchlist.")
    /// Sign In to TMDB
    public static let signInTitle = L10n.tr("Localizable", "detail_account.sign_in_title", fallback: "Sign In to TMDB")
    /// Couldn’t update your lists. Please try again.
    public static let updateFailed = L10n.tr("Localizable", "detail_account.update_failed", fallback: "Couldn’t update your lists. Please try again.")
    /// Watchlist
    public static let watchlist = L10n.tr("Localizable", "detail_account.watchlist", fallback: "Watchlist")
  }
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
