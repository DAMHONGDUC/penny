import AppIntents
import UIKit

/// Penny's action in Shortcuts, for the Apple Pay automation: opens the add screen with the amount and the merchant filled in.
/// Both are optional text: iOS sometimes hands over an empty value, and the amount arrives with its currency ("₫314.000").
@available(iOS 16.0, *)
struct LogToPennyIntent: AppIntent {
  static let title: LocalizedStringResource = "Ghi vào Penny"
  static let description = IntentDescription("Mở Penny với số tiền và nơi mua đã điền sẵn.")
  static let openAppWhenRun = true

  @Parameter(title: "Số tiền")
  var amount: String?

  @Parameter(title: "Nơi mua")
  var merchant: String?

  static var parameterSummary: some ParameterSummary {
    Summary("Ghi \(\.$amount) tại \(\.$merchant) vào Penny")
  }

  @MainActor
  func perform() async throws -> some IntentResult {
    if let link = Self.link(amount: amount, merchant: merchant) { await UIApplication.shared.open(link) }

    return .result()
  }

  /// The link the app already reads from a hand-made "Open URL" automation: penny://app/add?amount=&note=
  static func link(amount: String?, merchant: String?) -> URL? {
    var parts = URLComponents()

    parts.scheme = "penny"
    parts.host = "app"
    parts.path = "/add"
    parts.queryItems = [URLQueryItem(name: "amount", value: amount ?? ""), URLQueryItem(name: "note", value: merchant ?? "")]
    // A query reads "+" as a space, and URLComponents leaves it as it is.
    parts.percentEncodedQuery = parts.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")

    return parts.url
  }
}
