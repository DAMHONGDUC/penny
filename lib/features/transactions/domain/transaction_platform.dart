/// An app a purchase or ride was made on. Its id is what a transaction stores; the name is the brand's own.
final class TransactionPlatform {
  const TransactionPlatform(this.id, this.name);

  final String id;
  final String name;

  /// Its App Store icon, as the banks' are kept.
  String get logoAsset => '${TransactionPlatforms.logoFolder}$id.png';
}

/// The platforms offered when logging a transaction.
abstract final class TransactionPlatforms {
  static const String logoFolder = 'assets/platforms/';

  static const List<TransactionPlatform> all = <TransactionPlatform>[
    TransactionPlatform('grab', 'Grab'),
    TransactionPlatform('shopee', 'Shopee'),
    TransactionPlatform('tiktok_shop', 'TikTok Shop'),
    TransactionPlatform('xanh_sm', 'Xanh SM'),
  ];

  /// The platform with [id]; null for none or for an id this build does not know.
  static TransactionPlatform? byId(String? id) => id == null ? null : all.where((TransactionPlatform p) => p.id == id).firstOrNull;
}
