import UIKit
import UniformTypeIdentifiers

/// Penny in the share sheet: a bank receipt (picture or text) goes into the App Group inbox, and Penny matches it when it opens.
final class ShareViewController: UIViewController {
  static let group = "group.app.dd.penny"
  static let inbox = "inbox"

  private let label = UILabel()

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = UIColor.black.withAlphaComponent(0.3)
    let card = UIView()

    card.backgroundColor = .systemBackground
    card.layer.cornerRadius = 20
    card.translatesAutoresizingMaskIntoConstraints = false
    label.numberOfLines = 0
    label.textAlignment = .center
    label.font = .preferredFont(forTextStyle: .body)
    label.text = Self.text(vi: "Đang gửi tới Penny…", en: "Sending to Penny…")
    label.translatesAutoresizingMaskIntoConstraints = false
    card.addSubview(label)
    view.addSubview(card)
    NSLayoutConstraint.activate([
      card.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      card.centerYAnchor.constraint(equalTo: view.centerYAnchor),
      card.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.8),
      label.topAnchor.constraint(equalTo: card.topAnchor, constant: 24),
      label.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -24),
      label.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
      label.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
    ])
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    let providers = (extensionContext?.inputItems as? [NSExtensionItem] ?? []).flatMap { $0.attachments ?? [] }
    let done = DispatchGroup()
    var saved = 0

    for provider in providers {
      done.enter()
      save(provider) { ok in
        if ok { saved += 1 }
        done.leave()
      }
    }
    done.notify(queue: .main) {
      self.label.text = saved > 0
        ? Self.text(vi: "Đã gửi tới Penny. Mở Penny để xác nhận.", en: "Sent to Penny. Open Penny to confirm.")
        : Self.text(vi: "Penny không đọc được nội dung này.", en: "Penny could not read this.")
      DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
        self.extensionContext?.completeRequest(returningItems: nil)
      }
    }
  }

  private func save(_ provider: NSItemProvider, done: @escaping (Bool) -> Void) {
    if provider.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
      provider.loadItem(forTypeIdentifier: UTType.image.identifier, options: nil) { item, _ in
        let data: Data? = switch item {
        case let url as URL: try? Data(contentsOf: url)
        case let image as UIImage: image.jpegData(compressionQuality: 0.9)
        case let raw as Data: raw
        default: nil
        }
        done(data.map { Self.write($0, ext: "jpg") } ?? false)
      }
    } else if provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
      provider.loadItem(forTypeIdentifier: UTType.plainText.identifier, options: nil) { item, _ in
        done((item as? String)?.data(using: .utf8).map { Self.write($0, ext: "txt") } ?? false)
      }
    } else {
      done(false)
    }
  }

  private static func write(_ data: Data, ext: String) -> Bool {
    guard let root = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) else { return false }
    let folder = root.appendingPathComponent(inbox, isDirectory: true)

    do {
      try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
      try data.write(to: folder.appendingPathComponent("\(UUID().uuidString).\(ext)"))
      return true
    } catch {
      NSLog("PennyShare write failed: \(error)")
      return false
    }
  }

  private static func text(vi: String, en: String) -> String {
    Locale.preferredLanguages.first?.hasPrefix("vi") ?? false ? vi : en
  }
}
