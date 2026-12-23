import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/bootstrap/core_providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_style.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_error_boundary.dart';
import 'core/widgets/app_presenters.dart';
import 'features/lock/providers.dart';
import 'features/settings/providers.dart';
import 'features/sync/domain/sync_state.dart';
import 'features/sync/providers.dart';
import 'features/fixed_bills/presentation/reminder_sync.dart';
import 'features/home_widget/home_widget_updater.dart';
import 'features/log_reminder/presentation/log_reminder_sync.dart';
import 'features/savings/presentation/savings_reminder_sync.dart';
import 'l10n/app_localizations.dart';

class PennyApp extends ConsumerStatefulWidget {
  const PennyApp({super.key});

  /// The design frame every size is scaled from.
  static const Size designSize = Size(390, 844);

  static const Locale fallbackLocale = Locale('vi');

  static Locale resolveLocale(List<Locale>? preferred, Iterable<Locale> supported) {
    for (final Locale locale in preferred ?? const <Locale>[]) {
      for (final Locale candidate in supported) {
        if (candidate.languageCode == locale.languageCode) return candidate;
      }
    }

    return fallbackLocale;
  }

  @override
  ConsumerState<PennyApp> createState() => _PennyAppState();
}

class _PennyAppState extends ConsumerState<PennyApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => ref.read(lockProvider.notifier).appPaused(),
      onShow: () {
        ref.read(lockProvider.notifier).appResumed();
        unawaited(ref.read(syncProvider.notifier).syncIfDue());
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GoRouter router = ref.watch(routerProvider);
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final AppLanguage? language = ref.watch(languageProvider);
    final AppStyle style = ref.watch(appStyleProvider);
    final bool android = ref.watch(androidLookProvider);

    // Kept alive for the app's lifetime, so the 6-hour sync runs without the account card on screen.
    ref.listen<SyncState>(syncProvider, (SyncState? _, SyncState _) {});

    return ScreenUtilInit(
      designSize: PennyApp.designSize,
      minTextAdapt: true,
      builder: (BuildContext _, Widget? _) {
        return MaterialApp.router(
          onGenerateTitle: (BuildContext context) => AppLocalizations.of(context).appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(style, android),
          darkTheme: AppTheme.dark(style, android),
          themeMode: themeMode,
          locale: language?.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          // Vietnamese unless the phone asks for a language Penny has.
          localeListResolutionCallback: (List<Locale>? preferred, Iterable<Locale> supported) => PennyApp.resolveLocale(preferred, supported),
          localizationsDelegates: <LocalizationsDelegate<Object>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: router,
          builder: (BuildContext context, Widget? child) {
            final Widget app = ReminderSync(child: HomeWidgetUpdater(child: SavingsReminderSync(child: LogReminderSync(child: KeyboardDismiss(child: AppErrorBoundary(child: child ?? const SizedBox.shrink()))))));

            return AnnotatedRegion<SystemUiOverlayStyle>(value: AppTheme.statusBar(Theme.of(context).brightness), child: app);
          },
        );
      },
    );
  }
}
