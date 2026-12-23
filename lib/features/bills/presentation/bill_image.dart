import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../transactions/providers.dart';

/// The file behind a stored relative path, fetched from the cloud copy when this phone lacks it.
final FutureProviderFamily<File, String> billFileProvider =
    FutureProvider.family<File, String>((Ref ref, String relativePath) => ref.watch(billPhotoStoreProvider).fetch(relativePath));

/// A stored bill photo, cropped to its box; a missing file shows the receipt icon instead.
class BillImage extends ConsumerWidget {
  const BillImage({super.key, required this.path, this.fit = BoxFit.cover});

  final String path;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final File? file = ref.watch(billFileProvider(path)).value;
    final Widget missing = ColoredBox(color: palette.track, child: Center(child: AppIcon(AppIcons.receipt, color: palette.muted)));

    if (file == null) return missing;

    return Image.file(file, fit: fit, errorBuilder: (BuildContext _, Object _, StackTrace? _) {
      return missing;
    });
  }
}

/// Full screen, pinch to zoom.
class BillViewer extends StatelessWidget {
  const BillViewer({super.key, required this.path});

  static const double maxZoom = 5;

  final String path;

  static Future<void> show(BuildContext context, String path) =>
      showDialog<void>(context: context, useSafeArea: false, barrierColor: AppPalette.dark.background, builder: (BuildContext _) {
        return BillViewer(path: path);
      });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Stack(
      children: <Widget>[
        Positioned.fill(child: InteractiveViewer(maxScale: maxZoom, child: Center(child: BillImage(path: path, fit: BoxFit.contain)))),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.w8),
            child: IconButton(
              tooltip: l10n.commonClose,
              onPressed: () => context.pop(),
              icon: AppIcon(AppIcons.close, size: AppIconSize.large, color: AppPalette.dark.ink),
            ),
          ),
        ),
      ],
    );
  }
}
