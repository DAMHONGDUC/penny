import SwiftUI
import WidgetKit

/// Penny on the home and lock screen: what is left this month, today's budget, the last 7 days, what is due and the latest rows,
/// with Scan and Add one tap away. The app writes everything, already formatted in the user's language, to the App Group
/// (WidgetChannel in AppDelegate); the widget only reads it, so it never opens the database.
struct PennySnapshot {
  static let group = "group.app.dd.penny"
  static let key = "widget"

  /// One row under Coming up or Recent.
  struct Row: Identifiable {
    let id: Int
    var title: String
    var detail = ""
    var amount: String
    var income = false
    var fixed = false
    var overdue = false
    var url: URL

    static func list(_ raw: Any?) -> [Row] {
      guard let items = raw as? [[String: Any]] else { return [] }
      return items.enumerated().compactMap { index, item in
        guard let title = item["title"] as? String else { return nil }
        return Row(
          id: index,
          title: title,
          detail: item["date"] as? String ?? "",
          amount: item["amount"] as? String ?? "",
          income: item["income"] as? Bool ?? false,
          fixed: item["fixed"] as? Bool ?? false,
          overdue: item["overdue"] as? Bool ?? false,
          url: (item["url"] as? String).flatMap(URL.init(string:)) ?? PennyLinks.home
        )
      }
    }
  }

  var leftTitle = "Còn lại tháng này"
  var left = "—"
  var leftOver = false
  var monthUsed = 0.0
  var daysLeft = ""
  var perDay = ""
  var spentTitle = "Chi"
  var spent = ""
  var incomeTitle = "Thu"
  var income = ""
  var todayTitle = "Hôm nay"
  var today = ""
  var todayProgress: Double? = nil
  var todayOver = false
  var weekTitle = "7 ngày qua"
  var week: [Double] = []
  var weekTotal = ""
  var dueTitle = "Sắp đến hạn"
  var dueEmpty = ""
  var due: [Row] = []
  var recentTitle = "Gần đây"
  var recentEmpty = ""
  var recent: [Row] = []
  var scan = "Quét QR"
  var add = "Thêm"

  static func read() -> PennySnapshot {
    var s = PennySnapshot()
    guard let v = UserDefaults(suiteName: group)?.dictionary(forKey: key) else { return s }

    s.leftTitle = v["leftTitle"] as? String ?? s.leftTitle
    s.left = v["left"] as? String ?? s.left
    s.leftOver = v["leftOver"] as? Bool ?? false
    s.monthUsed = v["monthUsed"] as? Double ?? 0
    s.daysLeft = v["daysLeft"] as? String ?? ""
    s.perDay = v["perDay"] as? String ?? ""
    s.spentTitle = v["spentTitle"] as? String ?? s.spentTitle
    s.spent = v["spent"] as? String ?? ""
    s.incomeTitle = v["incomeTitle"] as? String ?? s.incomeTitle
    s.income = v["income"] as? String ?? ""
    s.todayTitle = v["todayTitle"] as? String ?? s.todayTitle
    s.today = v["today"] as? String ?? ""
    s.todayProgress = v["todayProgress"] as? Double
    s.todayOver = v["todayOver"] as? Bool ?? false
    s.weekTitle = v["weekTitle"] as? String ?? s.weekTitle
    s.week = v["week"] as? [Double] ?? []
    s.weekTotal = v["weekTotal"] as? String ?? ""
    s.dueTitle = v["dueTitle"] as? String ?? s.dueTitle
    s.dueEmpty = v["dueEmpty"] as? String ?? ""
    s.due = Row.list(v["due"])
    s.recentTitle = v["recentTitle"] as? String ?? s.recentTitle
    s.recentEmpty = v["recentEmpty"] as? String ?? ""
    s.recent = Row.list(v["recent"])
    s.scan = v["scan"] as? String ?? s.scan
    s.add = v["add"] as? String ?? s.add
    return s
  }

  /// What the gallery shows before the app has written anything.
  static let sample: PennySnapshot = {
    var s = PennySnapshot()
    s.left = "4.972.000 đ"
    s.monthUsed = 0.38
    s.daysLeft = "Còn 17 ngày"
    s.perDay = "292.470/ngày"
    s.spent = "−3.028.000"
    s.income = "+8.000.000"
    s.today = "120.000 / 300.000"
    s.todayProgress = 0.4
    s.week = [0.3, 0.6, 0.2, 1, 0.45, 0.1, 0.4]
    s.weekTotal = "1.840.000 đ"
    s.due = [Row(id: 0, title: "Tiền nhà", detail: "Hạn 18/12", amount: "−5.000.000", url: PennyLinks.home)]
    s.recent = [
      Row(id: 0, title: "Ăn trưa", amount: "−45.000", url: PennyLinks.home),
      Row(id: 1, title: "Cà phê", amount: "−30.000", url: PennyLinks.home),
      Row(id: 2, title: "Lương", amount: "+8.000.000", income: true, url: PennyLinks.home),
    ]
    return s
  }()
}

struct PennyEntry: TimelineEntry {
  let date: Date
  let snapshot: PennySnapshot
}

/// One entry, refreshed when the app saves (WidgetCenter.reloadAllTimelines) and otherwise at midnight, when "today" turns over.
struct PennyProvider: TimelineProvider {
  func placeholder(in context: Context) -> PennyEntry {
    PennyEntry(date: Date(), snapshot: .sample)
  }

  func getSnapshot(in context: Context, completion: @escaping (PennyEntry) -> Void) {
    completion(context.isPreview ? placeholder(in: context) : PennyEntry(date: Date(), snapshot: .read()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<PennyEntry>) -> Void) {
    let midnight = Calendar.current.startOfDay(for: Date().addingTimeInterval(86_400))
    completion(Timeline(entries: [PennyEntry(date: Date(), snapshot: .read())], policy: .after(midnight)))
  }
}

/// Penny's colours, matching AppPalette in light and dark: the orange primary, red money out, green money in, yellow fixed items.
enum PennyColors {
  static let primary = dynamic(light: 0xC2410C, dark: 0xF2884B)
  static let danger = dynamic(light: 0xB42318, dark: 0xF97066)
  static let expense = dynamic(light: 0xC0281C, dark: 0xF97066)
  static let income = dynamic(light: 0x12805C, dark: 0x4CC79A)
  static let fixed = dynamic(light: 0xA35A06, dark: 0xF2C55C)
  static let soft = primary.opacity(0.12)

  static func amount(income: Bool, fixed: Bool) -> Color {
    income ? self.income : (fixed ? self.fixed : expense)
  }

  private static func dynamic(light: UInt32, dark: UInt32) -> Color {
    Color(UIColor { $0.userInterfaceStyle == .dark ? rgb(dark) : rgb(light) })
  }

  private static func rgb(_ hex: UInt32) -> UIColor {
    UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
  }
}

enum PennyLinks {
  static let scan = URL(string: "penny://app/scan")!
  static let add = URL(string: "penny://app/add")!
  static let home = URL(string: "penny://app/")!
}

struct PennyWidgetView: View {
  @Environment(\.widgetFamily) private var family
  let entry: PennyEntry

  var body: some View {
    Group {
      switch family {
      case .systemMedium: medium
      default: small
      }
    }
    .widgetURL(PennyLinks.home)
    .pennyBackground()
  }

  private var snapshot: PennySnapshot { entry.snapshot }

  private var leftBlock: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(snapshot.leftTitle.uppercased())
        .font(.system(size: 11, weight: .semibold))
        .foregroundStyle(.secondary)
        .lineLimit(1)
      Text(snapshot.left)
        .font(.system(size: 24, weight: .bold, design: .rounded))
        .foregroundStyle(snapshot.leftOver ? PennyColors.danger : Color.primary)
        .minimumScaleFactor(0.5)
        .lineLimit(1)
    }
  }

  @ViewBuilder private var todayBlock: some View {
    if !snapshot.today.isEmpty {
      VStack(alignment: .leading, spacing: 6) {
        HStack {
          Text(snapshot.todayTitle).font(.system(size: 12, weight: .semibold))
          Spacer(minLength: 4)
          Text(snapshot.today)
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .foregroundStyle(snapshot.todayOver ? PennyColors.danger : .secondary)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
        }
        if let progress = snapshot.todayProgress {
          GeometryReader { geo in
            ZStack(alignment: .leading) {
              Capsule().fill(PennyColors.soft)
              Capsule()
                .fill(snapshot.todayOver ? PennyColors.danger : PennyColors.primary)
                .frame(width: geo.size.width * min(max(progress, 0), 1))
            }
          }
          .frame(height: 6)
        }
      }
    }
  }

  private var small: some View {
    VStack(alignment: .leading, spacing: 0) {
      leftBlock
      Spacer(minLength: 8)
      todayBlock
    }
  }

  private var medium: some View {
    HStack(spacing: 16) {
      VStack(alignment: .leading, spacing: 0) {
        leftBlock
        Spacer(minLength: 8)
        todayBlock
      }
      VStack(spacing: 8) {
        action(snapshot.scan, systemImage: "qrcode.viewfinder", url: PennyLinks.scan, filled: true)
        action(snapshot.add, systemImage: "pencil", url: PennyLinks.add, filled: false)
      }
      .frame(width: 112)
    }
  }

  private func action(_ title: String, systemImage: String, url: URL, filled: Bool) -> some View {
    Link(destination: url) {
      HStack(spacing: 6) {
        Image(systemName: systemImage).font(.system(size: 13, weight: .semibold))
        Text(title).font(.system(size: 13, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8)
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .foregroundStyle(filled ? Color.white : PennyColors.primary)
      .background(filled ? PennyColors.primary : PennyColors.soft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
  }
}

extension View {
  /// iOS 17 wants the widget's background declared as its container background; earlier systems draw it as a plain background.
  @ViewBuilder func pennyBackground() -> some View {
    if #available(iOSApplicationExtension 17.0, *) {
      containerBackground(for: .widget) { Color(UIColor.systemBackground) }
    } else {
      padding().background(Color(UIColor.systemBackground))
    }
  }
}

@main
struct PennyWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "PennyWidget", provider: PennyProvider()) { entry in
      PennyWidgetView(entry: entry)
    }
    .configurationDisplayName("Penny")
    .description("Còn lại tháng này và ngân sách hôm nay.")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}
