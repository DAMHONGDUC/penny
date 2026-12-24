import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
// Flutter's shortcuts library has a LockState too.
import 'package:material_ui/material_ui.dart' hide LockState;

import '../../features/account/presentation/account_screen.dart';
import '../../features/account/presentation/sign_in_screen.dart';
import '../../features/transactions/domain/entities/transaction_record.dart';
import '../../features/wallets/presentation/add_wallet_screen.dart';
import '../../features/wallets/presentation/wallet_screen.dart';
import '../../features/wallets/presentation/wallets_screen.dart';
import '../../features/savings/domain/savings_goal.dart';
import '../../features/savings/presentation/savings_goal_screen.dart';
import '../../features/categories/domain/enums/category_enums.dart';
import '../utils/money_utils.dart';
import '../widgets/app_error_boundary.dart';
import '../../features/bills/presentation/bills_screen.dart';
import '../../features/budget/presentation/budget_screen.dart';
import '../../features/categories/presentation/add_category_screen.dart';
import '../../features/categories/presentation/manage_categories_screen.dart';
import '../../features/export/presentation/export_screen.dart';
import '../../features/payment_methods/presentation/apple_pay_screen.dart';
import '../../features/payment_methods/presentation/payment_methods_screen.dart';
import '../../features/fixed_bills/presentation/fixed_bills_screen.dart';
import '../../features/fixed_bills/presentation/fixed_bill_detail_screen.dart';
import '../../features/lock/presentation/lock_screen.dart';
import '../../features/lock/providers.dart';
import '../../features/qr/domain/payment_qr.dart';
import '../../features/qr/presentation/pending_screen.dart';
import '../../features/qr/presentation/qr_confirm_screen.dart';
import '../../features/qr/presentation/scan_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/stats/presentation/stats_screen.dart';
import '../../features/transactions/presentation/add_transaction_screen.dart';
import '../../features/transactions/presentation/home_screen.dart';
import '../../features/transactions/presentation/search_screen.dart';
import '../../features/transactions/presentation/transaction_detail_screen.dart';
import '../../features/transactions/presentation/transactions_screen.dart';
import '../../features/log_reminder/presentation/log_reminder_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/quick_note/presentation/quick_note_screen.dart';
import '../../features/transactions/domain/entities/add_prefill.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/onboarding/providers.dart';
import 'app_routes.dart';
import 'app_shell.dart';
import 'expanded_page.dart';
import 'route_logger.dart';

final Provider<GoRouter> routerProvider = Provider<GoRouter>((Ref ref) {
  // Bumped when a gate changes, so the redirect runs again without rebuilding the router.
  final ValueNotifier<int> gateChanged = ValueNotifier<int>(0);

  ref
    ..listen<bool>(onboardedProvider, (bool? _, bool _) => gateChanged.value++)
    ..listen<LockState>(lockProvider, (LockState? _, LockState _) => gateChanged.value++)
    ..onDispose(gateChanged.dispose);

  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: gateChanged,
    redirect: (BuildContext _, GoRouterState state) => AppRouter.redirect(
      location: state.matchedLocation,
      target: AppRouter.inApp(state.uri),
      next: state.uri.queryParameters[AppRoutes.nextParam],
      onboarded: ref.read(onboardedProvider),
      locked: ref.read(lockProvider).locked,
    ),
    // No route is a full-screen dialog: iOS takes the back swipe away from those, and every screen keeps it.
    routes: <RouteBase>[
      GoRoute(path: AppRoutes.root, redirect: (BuildContext _, GoRouterState _) => AppRoutes.home),
      _ScreenRoute(path: AppRoutes.welcome, builder: (BuildContext _, GoRouterState _) {
        return const OnboardingScreen();
      }),
      _ScreenRoute(path: AppRoutes.lock, builder: (BuildContext _, GoRouterState _) {
        return const LockScreen();
      }),
      StatefulShellRoute.indexedStack(
        builder: (BuildContext _, GoRouterState _, StatefulNavigationShell shell) {
          return AppShell(shell: shell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(routes: <RouteBase>[_ScreenRoute(path: AppRoutes.home, builder: (BuildContext _, GoRouterState _) {
            return const HomeScreen();
          })]),
          StatefulShellBranch(
            routes: <RouteBase>[_ScreenRoute(path: AppRoutes.transactions, builder: (BuildContext _, GoRouterState _) {
              return const TransactionsScreen();
            })],
          ),
          StatefulShellBranch(routes: <RouteBase>[_ScreenRoute(path: AppRoutes.stats, builder: (BuildContext _, GoRouterState _) {
            return const StatsScreen();
          })]),
          StatefulShellBranch(
            routes: <RouteBase>[_ScreenRoute(path: AppRoutes.settings, builder: (BuildContext _, GoRouterState _) {
              return const SettingsScreen();
            })],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.add,
        pageBuilder: (BuildContext _, GoRouterState state) {
          final Widget screen = AppErrorBoundary(child: AddTransactionScreen(
            prefill: state.extra is AddPrefill ? state.extra! as AddPrefill : null,
            photo: state.extra is Uint8List ? state.extra! as Uint8List : null,
            amount: MoneyUtils.parseWallet(state.uri.queryParameters[AppRoutes.amountParam] ?? ''),
            title: state.uri.queryParameters[AppRoutes.noteParam],
            fromShortcut: state.uri.queryParameters.containsKey(AppRoutes.amountParam) && !state.uri.queryParameters.containsKey(AppRoutes.sampleParam),
          ));

          return state.uri.queryParameters.containsKey(AppRoutes.expandedParam)
              ? ExpandedPage(key: state.pageKey, child: screen)
              : MaterialPage<void>(key: state.pageKey, child: screen);
        },
      ),
      GoRoute(
        path: AppRoutes.scan,
        pageBuilder: (BuildContext _, GoRouterState state) => MaterialPage<void>(
          key: state.pageKey,
          child: AppErrorBoundary(child: ScanScreen(
            pick: state.uri.queryParameters[AppRoutes.modeParam] == AppRoutes.pickMode,
            receipt: state.uri.queryParameters[AppRoutes.modeParam] == AppRoutes.receiptMode,
          )),
        ),
      ),
      GoRoute(
        path: AppRoutes.qrConfirm,
        pageBuilder: (BuildContext _, GoRouterState state) => MaterialPage<void>(
          key: state.pageKey,
          child: AppErrorBoundary(child: QrConfirmRoute(qr: state.extra is PaymentQr ? state.extra! as PaymentQr : null, savedQrId: state.uri.queryParameters[AppRoutes.idParam])),
        ),
      ),
      GoRoute(
        path: AppRoutes.fixedBill,
        pageBuilder: (BuildContext _, GoRouterState state) =>
            MaterialPage<void>(
          key: state.pageKey,
          child: AppErrorBoundary(child: FixedBillDetailScreen(
            id: state.uri.queryParameters[AppRoutes.idParam],
            kind: CategoryKind.values.asNameMap()[state.uri.queryParameters[AppRoutes.kindParam]] ?? CategoryKind.expense,
          )),
        ),
      ),
      _ScreenRoute(path: AppRoutes.fixedBills, builder: (BuildContext _, GoRouterState _) {
        return const FixedBillsScreen();
      }),
      _ScreenRoute(
        path: AppRoutes.fixedBillDetail,
        builder: (BuildContext _, GoRouterState state) {
          return FixedBillDetailScreen(id: state.uri.queryParameters[AppRoutes.idParam] ?? '');
        },
      ),
      _ScreenRoute(path: AppRoutes.pending, builder: (BuildContext _, GoRouterState _) {
        return const PendingScreen();
      }),
      _ScreenRoute(path: AppRoutes.notifications, builder: (BuildContext _, GoRouterState _) {
        return const NotificationsScreen();
      }),
      _ScreenRoute(path: AppRoutes.quickNote, builder: (BuildContext _, GoRouterState _) {
        return const QuickNoteScreen();
      }),
      _ScreenRoute(path: AppRoutes.logReminder, builder: (BuildContext _, GoRouterState _) {
        return const LogReminderScreen();
      }),
      _ScreenRoute(path: AppRoutes.budget, builder: (BuildContext _, GoRouterState _) {
        return const BudgetScreen();
      }),
      _ScreenRoute(
        path: AppRoutes.savings,
        builder: (BuildContext _, GoRouterState state) {
          return SavingsGoalScreen(
            pot: SavingsPot.values.asNameMap()[state.uri.queryParameters[AppRoutes.potParam]] ?? SavingsPot.savings,
          );
        },
      ),
      _ScreenRoute(path: AppRoutes.search, builder: (BuildContext _, GoRouterState _) {
        return const SearchScreen();
      }),
      _ScreenRoute(
        path: AppRoutes.transaction,
        builder: (BuildContext _, GoRouterState state) {
          return TransactionDetailScreen(id: state.uri.queryParameters[AppRoutes.idParam] ?? '');
        },
      ),
      _ScreenRoute(path: AppRoutes.bills, builder: (BuildContext _, GoRouterState _) {
        return const BillsScreen();
      }),
      _ScreenRoute(path: AppRoutes.signIn, builder: (BuildContext _, GoRouterState _) {
        return const SignInScreen();
      }),
      _ScreenRoute(path: AppRoutes.account, builder: (BuildContext _, GoRouterState _) {
        return const AccountScreen();
      }),
      _ScreenRoute(path: AppRoutes.export, builder: (BuildContext _, GoRouterState _) {
        return const ExportScreen();
      }),
      _ScreenRoute(path: AppRoutes.applePay, builder: (BuildContext _, GoRouterState _) {
        return const ApplePayScreen();
      }),
      _ScreenRoute(path: AppRoutes.paymentMethods, builder: (BuildContext _, GoRouterState _) {
        return const PaymentMethodsScreen();
      }),
      _ScreenRoute(path: AppRoutes.categories, builder: (BuildContext _, GoRouterState _) {
        return const ManageCategoriesScreen();
      }),
      _ScreenRoute(path: AppRoutes.wallets, builder: (BuildContext _, GoRouterState _) {
        return const WalletsScreen();
      }),
      _ScreenRoute(path: AppRoutes.wallet, builder: (BuildContext _, GoRouterState state) {
        return WalletScreen(id: state.uri.queryParameters[AppRoutes.idParam] ?? '');
      }),
      GoRoute(
        path: AppRoutes.addWallet,
        pageBuilder: (BuildContext _, GoRouterState state) => MaterialPage<void>(
          key: state.pageKey,
          child: AppErrorBoundary(child: AddWalletScreen(kind: WalletKind.values.asNameMap()[state.uri.queryParameters[AppRoutes.kindParam]] ?? WalletKind.standard)),
        ),
      ),
      _ScreenRoute(
        path: AppRoutes.addCategory,
        builder: (BuildContext _, GoRouterState state) {
          return AddCategoryScreen(
            kind: CategoryKind.values.asNameMap()[state.uri.queryParameters[AppRoutes.kindParam]] ?? CategoryKind.expense,
          );
        },
      ),
    ],
  );

  final RouteLogger routeLogger = RouteLogger(router);

  ref
    ..onDispose(routeLogger.dispose)
    ..onDispose(router.dispose);

  return router;
});

/// A screen behind its own error boundary: when it fails, the tabs and the screens under it stay.
final class _ScreenRoute extends GoRoute {
  _ScreenRoute({required super.path, required GoRouterWidgetBuilder builder})
    : super(
        builder: (BuildContext context, GoRouterState state) {
          return AppErrorBoundary(child: builder(context, state));
        },
      );
}

final class AppRouter {
  /// The in-app part of a link: `penny://app/scan?mode=x` is `/scan?mode=x`.
  static String inApp(Uri uri) => uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;

  /// First launch → welcome pages; locked → lock screen, keeping a link's [target] as [AppRoutes.nextParam]; past a gate → that [next], else home.
  static String? redirect({
    required String location,
    required bool locked,
    bool onboarded = true,
    String? target,
    String? next,
  }) {
    if (!onboarded) return location == AppRoutes.welcome ? null : AppRoutes.welcome;
    if (locked) {
      if (location == AppRoutes.lock) return null;
      final bool keep = target != null && location != AppRoutes.home && !AppRoutes.gates.contains(location);

      return keep ? Uri(path: AppRoutes.lock, queryParameters: <String, String>{AppRoutes.nextParam: target}).toString() : AppRoutes.lock;
    }
    if (!AppRoutes.gates.contains(location)) return null;

    // Only an in-app path, so a crafted link cannot send the router anywhere else.
    return next != null && next.startsWith('/') && !next.startsWith('//') ? next : AppRoutes.home;
  }
}
