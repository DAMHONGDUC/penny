import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/month_utils.dart';
import '../../../../core/widgets/app_primitives.dart';
import '../../../../l10n/app_localizations.dart';
import '../../providers.dart';

/// "Tháng 12" with previous / next arrows; shared by Home and Statistics.
class MonthHeader extends ConsumerWidget {
  const MonthHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String monthKey = ref.watch(selectedMonthProvider);
    final SelectedMonthController controller = ref.read(selectedMonthProvider.notifier);
    final bool isCurrent = monthKey == MonthUtils.currentKey();

    return Row(
      children: <Widget>[
        Expanded(child: Text(l10n.homeMonth(MonthUtils.startOf(monthKey).month), style: AppTypography.title(palette))),
        _Arrow(icon: AppIcons.back, label: l10n.homePreviousMonth, onTap: controller.previous),
        _Arrow(icon: AppIcons.chevron, label: l10n.homeNextMonth, onTap: isCurrent ? null : controller.next),
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        child: SizedBox.square(
          dimension: AppSpacing.touchTarget,
          child: Center(child: AppIcon(icon, size: AppIconSize.large, color: onTap == null ? palette.faint : palette.ink)),
        ),
      ),
    );
  }
}
