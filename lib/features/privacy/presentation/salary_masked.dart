import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';

/// Shows [child] as is unless [salary] is set. A salary gets an eye in front: while hidden it shows [hidden], and a
/// tap on the eye or the amount shows every salary (after Face ID when the lock is on) or hides them again.
class SalaryMasked extends ConsumerWidget {
  const SalaryMasked({super.key, required this.salary, required this.child, required this.hidden});

  final bool salary;
  final Widget child;
  final Widget hidden;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!salary) return child;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool masked = ref.watch(salaryPrivacyProvider).masked;

    return Semantics(
      button: true,
      label: masked ? l10n.salaryHiddenLabel : l10n.salaryShownLabel,
      excludeSemantics: masked,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => unawaited(ref.read(salaryPrivacyProvider.notifier).toggle(l10n.salaryRevealReason)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppIcon(masked ? AppIcons.hidden : AppIcons.visible, size: AppIconSize.small, color: context.palette.muted),
            SizedBox(width: AppSpacing.w4),
            Flexible(child: masked ? hidden : child),
          ],
        ),
      ),
    );
  }
}
