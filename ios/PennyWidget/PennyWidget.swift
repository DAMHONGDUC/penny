import SwiftUI
import WidgetKit

/// Penny on the home screen: what is left this month and today's budget, with Scan and Add one tap away.
/// The app writes the numbers, already formatted in the user's language, to the App Group (WidgetChannel in
/// AppDelegate); the widget only reads them, so it never opens the database.
struct PennySnapshot {
  static let group = "group.app.dd.penny"
  static let key = "widget"

  var leftTitle = "Còn lại tháng này"
  var left = "—"
  var leftOver = false
  var todayTitle = "Hôm nay"
  var today = ""
  var todayProgress: Double? = nil
  var todayOver = false
  var scan = "Quét QR"
  var add = "Nhập tay"

  static func read() -> PennySnapshot {
    var snapshot = PennySnapshot()
    guard let values = UserDefaults(suiteName: group)?.dictionary(forKey: key) else { return snapshot }

    snapshot.leftTitle = values["leftTitle"] as? String ?? snapshot.leftTitle
    snapshot.left = values["left"] as? String ?? snapshot.left
    snapshot.leftOver = values["leftOver"] as? Bool ?? false
    snapshot.todayTitle = values["todayTitle"] as? String ?? snapshot.todayTitle
    snapshot.today = values["today"] as? String ?? ""
    snapshot.todayProgress = values["todayProgress"] as? Double
    snapshot.todayOver = values["todayOver"] as? Bool ?? false
    snapshot.scan = values["scan"] as? String ?? snapshot.scan
    snapshot.add = values["add"] as? String ?? snapshot.add
    return snapshot
  }
}

struct PennyEntry: TimelineEntry {
  let date: Date
  let snapshot: PennySnapshot
}

/// One entry, refreshed when the app saves (WidgetCenter.reloadAllTimelines) and otherwise at midnight, when "today" turns over.
struct PennyProvider: TimelineProvider {
  func placeholder(in context: Context) -> PennyEntry {
    PennyEntry(date: Date(), snapshot: PennySnapshot(left: "4.972.000 đ", today: "120.000 / 300.000", todayProgress: 0.4))
  }

  func getSnapshot(in context: Context, completion: @escaping (PennyEntry) -> Void) {
    completion(context.isPreview ? placeholder(in: context) : PennyEntry(date: Date(), snapshot: .read()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<PennyEntry>) -> Void) {
    let midnight = Calendar.current.startOfDay(for: Date().addingTimeInterval(86_400))
    completion(Timeline(entries: [PennyEntry(date: Date(), snapshot: .read())], policy: .after(midnight)))
  }
}

/// Penny's colours, matching AppPalette: the orange primary, red for over, the ink and muted greys from the system.
enum PennyColors {
  static let primary = Color(red: 0xC2 / 255, green: 0x41 / 255, blue: 0x0C / 255)
  static let danger = Color(red: 0xB4 / 255, green: 0x23 / 255, blue: 0x18 / 255)
  static let soft = primary.opacity(0.12)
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
