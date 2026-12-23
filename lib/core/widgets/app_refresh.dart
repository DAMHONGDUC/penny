import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:material_ui/material_ui.dart';

import '../logging/app_logger.dart';
import '../theme/app_motion.dart';
import '../theme/app_palette.dart';

/// Pull down to reload a screen's data: [providers] are thrown away and read again, so a list fed from the database
/// (or the cloud) queries it afresh. The list inside must use [physics], so a short list can still be pulled.
class AppRefresh extends ConsumerWidget {
  const AppRefresh({super.key, required this.providers, required this.child, this.screen = ''});

  /// Always scrollable, so the pull works even when everything fits on screen.
  static const ScrollPhysics physics = AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics());

  final List<ProviderOrFamily> providers;
  final Widget child;

  /// For the log line: which screen was refreshed.
  final String screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator.adaptive(
      color: context.palette.primary,
      onRefresh: () async {
        providers.forEach(ref.invalidate);
        AppLogger.info(LogFlow.database, 'screen/refresh', 'screen pulled to refresh', <String, Object?>{'screen': screen, 'providers': providers.length});
        await AppMotion.selection();
        // Long enough for the spinner to read as "done" rather than flicker; the streams refill on their own.
        await Future<void>.delayed(AppMotion.base);
      },
      child: child,
    );
  }
}
