import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
// Flutter's shortcuts library has a LockState too.
import 'package:material_ui/material_ui.dart' hide LockState;

import '../../features/categories/domain/enums/category_enums.dart';
import '../../features/bills/presentation/bills_screen.dart';
import '../../features/budget/presentation/budget_screen.dart';
import '../../features/categories/presentation/add_category_screen.dart';
import '../../features/categories/presentation/manage_categories_screen.dart';
import '../../features/export/presentation/export_screen.dart';
import '../../features/fixed_bills/presentation/fixed_bill_screen.dart';
import '../../features/fixed_bills/presentation/fixed_bills_screen.dart';
import '../../features/lock/presentation/lock_screen.dart';
import '../../features/lock/providers.dart';
import '../../features/qr/domain/viet_qr.dart';
import '../../features/qr/presentation/pending_screen.dart';
import '../../features/qr/presentation/qr_confirm_screen.dart';
import '../../features/qr/presentation/scan_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/stats/presentation/stats_screen.dart';
import '../../features/storage_mode/domain/storage_mode.dart';
import '../../features/storage_mode/presentation/storage_mode_screen.dart';
import '../../features/storage_mode/providers.dart';
import '../../features/transactions/presentation/add_transaction_screen.dart';
import '../../features/transactions/presentation/home_screen.dart';
import '../../features/transactions/presentation/search_screen.dart';
import '../../features/transactions/presentation/transaction_detail_screen.dart';
import '../../features/transactions/presentation/transactions_screen.dart';
import 'app_routes.dart';
import 'app_shell.dart';

final Provider<GoRouter> routerProvider = Provider<GoRouter>((Ref ref) {
  // Bumped when a gate changes, so the redirect runs again without rebuilding the router.
  final ValueNotifier<int> gateChanged = ValueNotifier<int>(0);

  ref
    ..listen<StorageMode?>(storageModeProvider, (StorageMode? _, StorageMode? _) => gateChanged.value++)
    ..listen<LockState>(lockProvider, (LockState? _, LockState _) => gateChanged.value++)
    ..onDispose(gateChanged.dispose);

  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: gateChanged,
    redirect: (BuildContext _, GoRouterState state) => AppRouter.redirect(
      location: state.matchedLocation,
      mode: ref.read(storageModeProvider),
      locked: ref.read(lockProvider).locked,
    ),
    routes: <RouteBase>[
      GoRoute(path: AppRoutes.storage, builder: (BuildContext _, GoRouterState _) => const StorageModeScreen()),
      GoRoute(path: AppRoutes.lock, builder: (BuildContext _, GoRouterState _) => const LockScreen()),
      StatefulShellRoute.indexedStack(
        builder: (BuildContext _, GoRouterState _, StatefulNavigationShell shell) => AppShell(shell: shell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(routes: <RouteBase>[GoRoute(path: AppRoutes.home, builder: (BuildContext _, GoRouterState _) => const HomeScreen())]),
          StatefulShellBranch(
            routes: <RouteBase>[GoRoute(path: AppRoutes.transactions, builder: (BuildContext _, GoRouterState _) => const TransactionsScreen())],
          ),
          StatefulShellBranch(routes: <RouteBase>[GoRoute(path: AppRoutes.stats, builder: (BuildContext _, GoRouterState _) => const StatsScreen())]),
          StatefulShellBranch(
            routes: <RouteBase>[GoRoute(path: AppRoutes.settings, builder: (BuildContext _, GoRouterState _) => const SettingsScreen())],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.add,
        pageBuilder: (BuildContext _, GoRouterState state) => MaterialPage<void>(key: state.pageKey, fullscreenDialog: true, child: AddTransactionScreen(camera: state.uri.queryParameters[AppRoutes.photoParam] == AppRoutes.cameraPhoto)),
      ),
      GoRoute(
        path: AppRoutes.scan,
        pageBuilder: (BuildContext _, GoRouterState state) => MaterialPage<void>(
          key: state.pageKey,
          fullscreenDialog: true,
          child: ScanScreen(pick: state.uri.queryParameters[AppRoutes.modeParam] == AppRoutes.pickMode),
        ),
      ),
      GoRoute(
        path: AppRoutes.qrConfirm,
        pageBuilder: (BuildContext _, GoRouterState state) => MaterialPage<void>(
          key: state.pageKey,
          fullscreenDialog: true,
          child: QrConfirmRoute(qr: state.extra is VietQr ? state.extra! as VietQr : null, savedQrId: state.uri.queryParameters[AppRoutes.idParam]),
        ),
      ),
      GoRoute(
        path: AppRoutes.fixedBill,
        pageBuilder: (BuildContext _, GoRouterState state) =>
            MaterialPage<void>(key: state.pageKey, fullscreenDialog: true, child: FixedBillScreen(id: state.uri.queryParameters[AppRoutes.idParam])),
      ),
      GoRoute(path: AppRoutes.fixedBills, builder: (BuildContext _, GoRouterState _) => const FixedBillsScreen()),
      GoRoute(path: AppRoutes.pending, builder: (BuildContext _, GoRouterState _) => const PendingScreen()),
      GoRoute(path: AppRoutes.budget, builder: (BuildContext _, GoRouterState _) => const BudgetScreen()),
      GoRoute(path: AppRoutes.search, builder: (BuildContext _, GoRouterState _) => const SearchScreen()),
      GoRoute(
        path: AppRoutes.transaction,
        builder: (BuildContext _, GoRouterState state) => TransactionDetailScreen(id: state.uri.queryParameters[AppRoutes.idParam] ?? ''),
      ),
      GoRoute(path: AppRoutes.bills, builder: (BuildContext _, GoRouterState _) => const BillsScreen()),
      GoRoute(path: AppRoutes.export, builder: (BuildContext _, GoRouterState _) => const ExportScreen()),
      GoRoute(path: AppRoutes.categories, builder: (BuildContext _, GoRouterState _) => const ManageCategoriesScreen()),
      GoRoute(
        path: AppRoutes.addCategory,
        builder: (BuildContext _, GoRouterState state) => AddCategoryScreen(
          kind: CategoryKind.values.asNameMap()[state.uri.queryParameters[AppRoutes.kindParam]] ?? CategoryKind.expense,
        ),
      ),
    ],
  );

  ref.onDispose(router.dispose);

  return router;
});

final class AppRouter {
  /// First launch → storage choice; locked → lock screen; past a gate → home.
  static String? redirect({required String location, required StorageMode? mode, required bool locked}) {
    if (mode == null) return location == AppRoutes.storage ? null : AppRoutes.storage;
    if (locked) return location == AppRoutes.lock ? null : AppRoutes.lock;

    return AppRoutes.gates.contains(location) ? AppRoutes.home : null;
  }
}
