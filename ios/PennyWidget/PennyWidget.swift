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
    content.widgetURL(PennyLinks.home)
  }

  @ViewBuilder private var content: some View {
    switch family {
    case .systemSmall: small.pennyBackground()
    case .systemMedium: medium.pennyBackground()
    case .systemLarge: large.pennyBackground()
    default:
      if #available(iOSApplicationExtension 16.0, *) {
        PennyAccessoryView(snapshot: snapshot).accessoryBackground()
      } else {
        small.pennyBackground()
      }
    }
  }

  private var snapshot: PennySnapshot { entry.snapshot }

  // MARK: Sizes

  /// The month as a ring, what is left under it, today's bar at the bottom.
  private var small: some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack(alignment: .center) {
        PennyRing(progress: snapshot.monthUsed, over: snapshot.leftOver).frame(width: 30, height: 30)
        Spacer(minLength: 4)
        caption(snapshot.daysLeft)
      }
      Spacer(minLength: 6)
      leftBlock(size: 22)
      if !snapshot.perDay.isEmpty { caption(snapshot.perDay).padding(.top, 2) }
      Spacer(minLength: 6)
      todayBlock
    }
  }

  /// The month on the left; Scan and Add, then the last 7 days on the right.
  private var medium: some View {
    HStack(alignment: .top, spacing: 16) {
      VStack(alignment: .leading, spacing: 0) {
        leftBlock(size: 24)
        caption([snapshot.daysLeft, snapshot.perDay].filter { !$0.isEmpty }.joined(separator: " · ")).padding(.top, 2)
        Spacer(minLength: 6)
        if snapshot.today.isEmpty { totals } else { todayBlock }
      }
      VStack(alignment: .trailing, spacing: 0) {
        actions
        Spacer(minLength: 8)
        weekChart(height: 40)
      }
      .frame(width: 118)
    }
  }

  /// Everything: the month, its totals and today, the week, what is due and the latest rows.
  private var large: some View {
    VStack(alignment: .leading, spacing: 10) {
      HStack(alignment: .top) {
        VStack(alignment: .leading, spacing: 2) {
          leftBlock(size: 26)
          caption([snapshot.daysLeft, snapshot.perDay].filter { !$0.isEmpty }.joined(separator: " · "))
        }
        Spacer(minLength: 8)
        actions
      }
      totals
      todayBlock
      weekChart(height: 36)
      section(snapshot.dueTitle, rows: Array(snapshot.due.prefix(2)), empty: snapshot.dueEmpty, dueRows: true)
      section(snapshot.recentTitle, rows: Array(snapshot.recent.prefix(3)), empty: snapshot.recentEmpty, dueRows: false)
      Spacer(minLength: 0)
    }
  }

  // MARK: Blocks

  private func leftBlock(size: CGFloat) -> some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(snapshot.leftTitle)
        .font(.system(size: 12, weight: .semibold))
        .foregroundStyle(.secondary)
        .lineLimit(1)
      Text(snapshot.left)
        .font(.system(size: size, weight: .bold, design: .rounded))
        .foregroundStyle(snapshot.leftOver ? PennyColors.danger : Color.primary)
        .minimumScaleFactor(0.5)
        .lineLimit(1)
    }
  }

  /// Out in red and in in green, side by side.
  private var totals: some View {
    HStack(spacing: 12) {
      total(snapshot.spentTitle, snapshot.spent, color: PennyColors.expense)
      total(snapshot.incomeTitle, snapshot.income, color: PennyColors.income)
      Spacer(minLength: 0)
    }
  }

  private func total(_ title: String, _ value: String, color: Color) -> some View {
    HStack(spacing: 4) {
      Text(title).font(.system(size: 11, weight: .semibold)).foregroundStyle(.secondary)
      Text(value)
        .font(.system(size: 13, weight: .semibold, design: .rounded))
        .foregroundStyle(color)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }
  }

  @ViewBuilder private var todayBlock: some View {
    if !snapshot.today.isEmpty {
      VStack(alignment: .leading, spacing: 6) {
        HStack {
          Text(snapshot.todayTitle).font(.system(size: 12, weight: .semibold)).fixedSize()
          Spacer(minLength: 4)
          Text(snapshot.today)
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .foregroundStyle(snapshot.todayOver ? PennyColors.danger : .secondary)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .layoutPriority(1)
        }
        if let progress = snapshot.todayProgress {
          PennyBar(progress: progress, over: snapshot.todayOver).frame(height: 6)
        }
      }
    }
  }

  /// One bar a day, today last and in full colour.
  @ViewBuilder private func weekChart(height: CGFloat) -> some View {
    if !snapshot.week.isEmpty {
      VStack(alignment: .leading, spacing: 4) {
        HStack(alignment: .bottom, spacing: 4) {
          ForEach(Array(snapshot.week.enumerated()), id: \.offset) { index, value in
            RoundedRectangle(cornerRadius: 2, style: .continuous)
              .fill(index == snapshot.week.count - 1 ? PennyColors.primary : PennyColors.primary.opacity(0.3))
              .frame(height: max(3, height * min(max(value, 0), 1)))
              .frame(maxWidth: .infinity, maxHeight: height, alignment: .bottom)
          }
        }
        .frame(height: height)
        HStack {
          caption(snapshot.weekTitle)
          Spacer(minLength: 4)
          caption(snapshot.weekTotal)
        }
      }
    }
  }

  /// Scan filled, Add soft: two round buttons.
  private var actions: some View {
    HStack(spacing: 8) {
      round(systemImage: "qrcode.viewfinder", url: PennyLinks.scan, label: snapshot.scan, filled: true)
      round(systemImage: "plus", url: PennyLinks.add, label: snapshot.add, filled: false)
    }
  }

  private func round(systemImage: String, url: URL, label: String, filled: Bool) -> some View {
    Link(destination: url) {
      Image(systemName: systemImage)
        .font(.system(size: 15, weight: .semibold))
        .foregroundStyle(filled ? Color.white : PennyColors.primary)
        .frame(width: 36, height: 36)
        .background(filled ? PennyColors.primary : PennyColors.soft, in: Circle())
    }
    .accessibilityLabel(label)
  }

  @ViewBuilder private func section(_ title: String, rows: [PennySnapshot.Row], empty: String, dueRows: Bool) -> some View {
    VStack(alignment: .leading, spacing: 5) {
      Text(title).font(.system(size: 12, weight: .semibold)).foregroundStyle(.secondary)
      if rows.isEmpty {
        caption(empty)
      } else {
        ForEach(rows) { row in
          Link(destination: row.url) { line(row, dueRow: dueRows) }
        }
      }
    }
  }

  /// A dot in the amount's colour, the title, its due date if any, the amount. Fixed items due are yellow, overdue red.
  private func line(_ row: PennySnapshot.Row, dueRow: Bool) -> some View {
    let color = dueRow && row.overdue ? PennyColors.danger : PennyColors.amount(income: row.income, fixed: dueRow || row.fixed)
    return HStack(spacing: 8) {
      Circle().fill(color).frame(width: 6, height: 6)
      Text(row.title).font(.system(size: 13, weight: .medium)).lineLimit(1)
      if !row.detail.isEmpty {
        Text(row.detail)
          .font(.system(size: 11, weight: row.overdue ? .semibold : .regular))
          .foregroundStyle(row.overdue ? PennyColors.danger : .secondary)
          .lineLimit(1)
      }
      Spacer(minLength: 4)
      Text(row.amount)
        .font(.system(size: 13, weight: .semibold, design: .rounded))
        .foregroundStyle(PennyColors.amount(income: row.income, fixed: dueRow || row.fixed))
        .lineLimit(1)
    }
  }

  private func caption(_ text: String) -> some View {
    Text(text)
      .font(.system(size: 11, weight: .medium, design: .rounded))
      .foregroundStyle(.secondary)
      .lineLimit(1)
      .minimumScaleFactor(0.8)
  }
}

/// The month's share used, as a ring; red once the month is in the red.
struct PennyRing: View {
  let progress: Double
  let over: Bool

  var body: some View {
    ZStack {
      Circle().stroke(PennyColors.soft, lineWidth: 5)
      Circle()
        .trim(from: 0, to: over ? 1 : min(max(progress, 0), 1))
        .stroke(over ? PennyColors.danger : PennyColors.primary, style: StrokeStyle(lineWidth: 5, lineCap: .round))
        .rotationEffect(.degrees(-90))
    }
  }
}

struct PennyBar: View {
  let progress: Double
  let over: Bool

  var body: some View {
    GeometryReader { geo in
      ZStack(alignment: .leading) {
        Capsule().fill(PennyColors.soft)
        Capsule()
          .fill(over ? PennyColors.danger : PennyColors.primary)
          .frame(width: geo.size.width * min(max(progress, 0), 1))
      }
    }
  }
}

/// The lock screen: a gauge (today, else the month), a two-line card, or one line beside the clock. The system tints them.
@available(iOSApplicationExtension 16.0, *)
struct PennyAccessoryView: View {
  @Environment(\.widgetFamily) private var family
  let snapshot: PennySnapshot

  var body: some View {
    switch family {
    case .accessoryCircular: circular
    case .accessoryInline: Text("\(Image(systemName: "wallet.pass")) \(snapshot.left)")
    default: rectangular
    }
  }

  private var circular: some View {
    let progress = snapshot.todayProgress ?? snapshot.monthUsed
    return Gauge(value: min(max(progress, 0), 1)) {
      Image(systemName: "wallet.pass")
    } currentValueLabel: {
      Text("\(Int((min(max(progress, 0), 9.99) * 100).rounded()))")
        .font(.system(.body, design: .rounded))
    }
    .gaugeStyle(.accessoryCircular)
  }

  private var rectangular: some View {
    VStack(alignment: .leading, spacing: 1) {
      Text(snapshot.leftTitle).font(.system(size: 12, weight: .semibold)).widgetAccentable().lineLimit(1)
      Text(snapshot.left).font(.system(size: 17, weight: .bold, design: .rounded)).minimumScaleFactor(0.6).lineLimit(1)
      if !snapshot.today.isEmpty {
        Text("\(snapshot.todayTitle) \(snapshot.today)").font(.system(size: 12, design: .rounded)).lineLimit(1).minimumScaleFactor(0.7)
      } else if !snapshot.daysLeft.isEmpty {
        Text(snapshot.daysLeft).font(.system(size: 12)).lineLimit(1)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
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

  /// Lock screen widgets draw on the wallpaper: an empty container background on iOS 17, nothing before.
  @ViewBuilder func accessoryBackground() -> some View {
    if #available(iOSApplicationExtension 17.0, *) {
      containerBackground(for: .widget) { Color.clear }
    } else {
      self
    }
  }
}

@main
struct PennyWidget: Widget {
  private var families: [WidgetFamily] {
    var list: [WidgetFamily] = [.systemSmall, .systemMedium, .systemLarge]
    if #available(iOSApplicationExtension 16.0, *) {
      list += [.accessoryCircular, .accessoryRectangular, .accessoryInline]
    }
    return list
  }

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "PennyWidget", provider: PennyProvider()) { entry in
      PennyWidgetView(entry: entry)
    }
    .configurationDisplayName("Penny")
    .description("Còn lại tháng này, ngân sách hôm nay, 7 ngày qua và các khoản sắp đến hạn.")
    .supportedFamilies(families)
  }
}
