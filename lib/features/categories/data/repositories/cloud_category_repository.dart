import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/firebase/cloud_seed.dart';
import '../../../../core/firebase/cloud_write.dart';
import '../../../../core/firebase/user_store.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/utils/id_utils.dart';
import '../../domain/entities/category.dart';
import '../../domain/enums/category_enums.dart';
import '../../domain/repositories/category_repository.dart';
import '../cloud/category_doc.dart';
import '../default_categories.dart';

/// Categories in Firestore (cloud mode): templates, and a copy per month under `months/{yyyy-MM}`.
final class CloudCategoryRepository implements CategoryRepository {
  const CloudCategoryRepository(this._store);

  final UserStore _store;

  @override
  Future<void> ensureMonth(String monthKey) async {
    try {
      await CloudSeed.ensure(_store);
      final DocumentSnapshot<Map<String, Object?>> month = await _store.months.doc(monthKey).get();

      if (month.exists) {
        AppLogger.info(LogFlow.categories, 'ensureMonth', <String, Object?>{'month': monthKey, 'created': false});

        return;
      }
      final QuerySnapshot<Map<String, Object?>> templates = await _store.categoryTemplates.get();
      final List<void Function(WriteBatch batch)> writes = <void Function(WriteBatch batch)>[
        for (final QueryDocumentSnapshot<Map<String, Object?>> template in templates.docs)
          (WriteBatch batch) => batch.set(_store.monthCategories(monthKey).doc(template.id), template.data()),
        (WriteBatch batch) => batch.set(_store.months.doc(monthKey), <String, Object?>{CategoryDoc.initializedAt: CloudTime.write(DateTime.now())}),
      ];

      CloudWrite.batched(LogFlow.categories, 'ensureMonth', _store.db, writes, <String, Object?>{'month': monthKey, 'created': true});
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.categories, 'ensureMonth failed', error, stackTrace, <String, Object?>{'month': monthKey});
      rethrow;
    }
  }

  @override
  Stream<List<Category>> watchMonth(String monthKey, CategoryKind kind, {bool includeHidden = false}) =>
      _store.monthCategories(monthKey).where(CategoryDoc.kind, isEqualTo: kind.name).snapshots().map((QuerySnapshot<Map<String, Object?>> snapshot) {
        final List<Category> categories = snapshot.docs
            .map((QueryDocumentSnapshot<Map<String, Object?>> doc) => CategoryDoc.read(doc.id, doc.data()))
            .where((Category category) => includeHidden || !category.hidden)
            .toList()
          ..sort((Category a, Category b) => a.sortOrder.compareTo(b.sortOrder));

        return categories;
      });

  @override
  Future<String> add({
    required String monthKey,
    required String name,
    required String iconKey,
    required CategoryKind kind,
    required bool inDailyBudget,
    required CategoryScope scope,
    int? tone,
  }) async {
    final String id = IdUtils.newId();
    final Map<String, Object?> logData = <String, Object?>{'id': id, 'month': monthKey, 'kind': kind.name, 'scope': scope.name};

    try {
      final QuerySnapshot<Map<String, Object?>> current = await _store.monthCategories(monthKey).where(CategoryDoc.kind, isEqualTo: kind.name).get();
      final int sortOrder = current.docs.fold(-1, (int top, QueryDocumentSnapshot<Map<String, Object?>> doc) {
            final int order = CategoryDoc.read(doc.id, doc.data()).sortOrder;

            return order > top ? order : top;
          }) +
          1;
      final Map<String, Object?> data = CategoryDoc.write(
        Category(id: id, name: name, iconKey: iconKey, kind: kind, role: CategoryRole.spending, sortOrder: sortOrder, inDailyBudget: inDailyBudget, tone: tone),
      );
      final List<String> months = <String>[monthKey, if (scope == CategoryScope.thisMonthAndLater) ...await _monthsAfter(monthKey)];

      CloudWrite.batched(LogFlow.categories, 'add category', _store.db, <void Function(WriteBatch batch)>[
        if (scope == CategoryScope.thisMonthAndLater) (WriteBatch batch) => batch.set(_store.categoryTemplates.doc(id), data),
        for (final String month in months) (WriteBatch batch) => batch.set(_store.monthCategories(month).doc(id), data),
      ], <String, Object?>{...logData, 'months': months.length});

      return id;
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.categories, 'add category failed', error, stackTrace, logData);
      rethrow;
    }
  }

  @override
  Future<void> update({required String monthKey, required String id, String? name, String? iconKey, int? tone, bool? hidden}) async {
    final Map<String, Object?> changes = <String, Object?>{
      CategoryDoc.name: ?name,
      CategoryDoc.iconKey: ?iconKey,
      CategoryDoc.tone: ?tone,
      CategoryDoc.hidden: ?hidden,
    };
    final Map<String, Object?> logData = <String, Object?>{'month': monthKey, 'id': id, 'renamed': name != null, 'icon': iconKey, 'tone': tone, 'hidden': hidden};

    if (changes.isEmpty) return;
    try {
      await _writeFrom(monthKey, 'update category', <String, Map<String, Object?>>{id: changes}, logData);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.categories, 'update category failed', error, stackTrace, logData);
      rethrow;
    }
  }

  @override
  Future<void> reorder({required String monthKey, required List<String> orderedIds}) async {
    final Map<String, Object?> logData = <String, Object?>{'month': monthKey, 'count': orderedIds.length};

    try {
      await _writeFrom(monthKey, 'reorder categories', <String, Map<String, Object?>>{
        for (final (int index, String id) in orderedIds.indexed) id: <String, Object?>{CategoryDoc.sortOrder: index},
      }, logData);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.categories, 'reorder categories failed', error, stackTrace, logData);
      rethrow;
    }
  }

  @override
  Future<void> restoreDefaults(String monthKey) async {
    final Map<String, Object?> logData = <String, Object?>{'month': monthKey};

    try {
      final Set<String> ids = <String>{
        ...(await _store.categoryTemplates.get()).docs.map((QueryDocumentSnapshot<Map<String, Object?>> doc) => doc.id),
        ...(await _store.monthCategories(monthKey).get()).docs.map((QueryDocumentSnapshot<Map<String, Object?>> doc) => doc.id),
      };
      final Map<String, DefaultCategory> defaults = <String, DefaultCategory>{for (final DefaultCategory category in DefaultCategories.all) category.id: category};

      await _writeFrom(monthKey, 'restore defaults', <String, Map<String, Object?>>{
        for (final String id in ids)
          id: <String, Object?>{
            CategoryDoc.hidden: false,
            if (defaults[id] != null) CategoryDoc.name: defaults[id]!.name,
            if (defaults[id] != null) CategoryDoc.iconKey: defaults[id]!.iconKey,
            if (defaults[id] != null) CategoryDoc.tone: null,
          },
      }, logData);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.categories, 'restore defaults failed', error, stackTrace, logData);
      rethrow;
    }
  }

  /// Applies [changes] (id → fields) to [monthKey], every later month and the templates; only documents that exist are touched.
  Future<void> _writeFrom(String monthKey, String action, Map<String, Map<String, Object?>> changes, Map<String, Object?> logData) async {
    final List<String> months = <String>[monthKey, ...await _monthsAfter(monthKey)];
    final List<DocumentReference<Map<String, Object?>>> targets = <DocumentReference<Map<String, Object?>>>[];

    for (final String month in months) {
      final QuerySnapshot<Map<String, Object?>> existing = await _store.monthCategories(month).get();

      targets.addAll(existing.docs.where((QueryDocumentSnapshot<Map<String, Object?>> doc) => changes.containsKey(doc.id)).map((QueryDocumentSnapshot<Map<String, Object?>> doc) => doc.reference));
    }
    // A "this month only" category has no template; it is simply not in this list.
    final QuerySnapshot<Map<String, Object?>> templates = await _store.categoryTemplates.get();

    targets.addAll(templates.docs.where((QueryDocumentSnapshot<Map<String, Object?>> doc) => changes.containsKey(doc.id)).map((QueryDocumentSnapshot<Map<String, Object?>> doc) => doc.reference));
    CloudWrite.batched(
      LogFlow.categories,
      action,
      _store.db,
      <void Function(WriteBatch batch)>[for (final DocumentReference<Map<String, Object?>> target in targets) (WriteBatch batch) => batch.update(target, changes[target.id]!)],
      <String, Object?>{...logData, 'months': months.length, 'docs': targets.length},
    );
  }

  Future<List<String>> _monthsAfter(String monthKey) async {
    final QuerySnapshot<Map<String, Object?>> later = await _store.months.where(FieldPath.documentId, isGreaterThan: monthKey).get();

    return later.docs.map((QueryDocumentSnapshot<Map<String, Object?>> doc) => doc.id).toList();
  }
}
