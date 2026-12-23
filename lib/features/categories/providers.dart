import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../../core/bootstrap/core_providers.dart';
import 'data/repositories/local_category_repository.dart';
import 'domain/entities/category.dart';
import 'domain/enums/category_enums.dart';
import 'domain/repositories/category_repository.dart';

final Provider<CategoryRepository> categoryRepositoryProvider =
    Provider<CategoryRepository>((Ref ref) => LocalCategoryRepository(ref.watch(databaseProvider)));

/// Completes once [monthKey] has its categories; screens wait on it before reading the month.
final FutureProviderFamily<void, String> monthReadyProvider =
    FutureProvider.family<void, String>((Ref ref, String monthKey) => ref.watch(categoryRepositoryProvider).ensureMonth(monthKey));

final StreamProviderFamily<List<Category>, (String, CategoryKind)> monthCategoriesProvider =
    StreamProvider.family<List<Category>, (String, CategoryKind)>((Ref ref, (String, CategoryKind) key) async* {
  await ref.watch(monthReadyProvider(key.$1).future);
  yield* ref.watch(categoryRepositoryProvider).watchMonth(key.$1, key.$2);
});

/// The month's categories hidden ones included, for the manage screen.
final StreamProviderFamily<List<Category>, (String, CategoryKind)> manageCategoriesProvider =
    StreamProvider.family<List<Category>, (String, CategoryKind)>((Ref ref, (String, CategoryKind) key) async* {
  await ref.watch(monthReadyProvider(key.$1).future);
  yield* ref.watch(categoryRepositoryProvider).watchMonth(key.$1, key.$2, includeHidden: true);
});

/// One look at a month's categories on offer, for code with no screen watching them: a stream nobody listens to is paused,
/// so awaiting [monthCategoriesProvider] there may never end.
final Provider<Future<List<Category>> Function(String month, CategoryKind kind)> readCategoriesProvider =
    Provider<Future<List<Category>> Function(String month, CategoryKind kind)>((Ref ref) => (String month, CategoryKind kind) async {
  await ref.read(monthReadyProvider(month).future);

  return ref.read(categoryRepositoryProvider).watchMonth(month, kind).first;
});
