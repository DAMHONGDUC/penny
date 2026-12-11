import 'package:cloud_firestore/cloud_firestore.dart';

import '../../features/categories/data/cloud/category_doc.dart';
import '../../features/categories/data/default_categories.dart';
import '../../features/transactions/data/default_wallets.dart';
import '../logging/app_logger.dart';
import 'cloud_write.dart';
import 'user_store.dart';

/// The cloud twin of `AppDatabase.seedDefaults`: default templates and wallets, written once per account.
final class CloudSeed {
  static const String walletName = 'name';
  static const String walletOrder = 'sortOrder';

  /// The user document records the seed, so a second device or a reinstall never overwrites edits.
  static Future<void> ensure(UserStore store) async {
    final DocumentSnapshot<Map<String, Object?>> user = await store.user.get();

    if (user.data()?[UserStore.seededAtField] != null) return;
    final List<void Function(WriteBatch batch)> writes = <void Function(WriteBatch batch)>[
      for (final (int index, DefaultCategory category) in DefaultCategories.all.indexed)
        (WriteBatch batch) => batch.set(store.categoryTemplates.doc(category.id), CategoryDoc.fromDefault(category, index)),
      for (final (int index, (String, String) wallet) in DefaultWallets.all.indexed)
        (WriteBatch batch) => batch.set(store.wallets.doc(wallet.$1), <String, Object?>{walletName: wallet.$2, walletOrder: index}),
      (WriteBatch batch) => batch.set(store.user, <String, Object?>{UserStore.seededAtField: CloudTime.write(DateTime.now())}, SetOptions(merge: true)),
    ];

    CloudWrite.batched(LogFlow.categories, 'cloud seed', store.db, writes, <String, Object?>{'uid': store.uid});
  }
}
