import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_controls.dart';
import 'app_info_sheet.dart';
import 'app_primitives.dart';

/// The one card of a detail screen: its title above it, outside the card, then an [AppCard] holding [child].
/// A typed field shows an [AppEditIcon] inside the card, never next to this title; a picked field keeps its chevron.
class AppCardSection extends StatelessWidget {
  const AppCardSection({super.key, required this.title, required this.child, this.onTap, this.caption, this.captionColor, this.info});

  final String title;
  final Widget child;
  final VoidCallback? onTap;

  /// A short muted note beside the title, on its line, outside the card, such as an amount's cap.
  final String? caption;

  /// The caption's colour; null is muted.
  final Color? captionColor;

  /// The section's explanation, behind an info icon beside the title.
  final AppInfoButton? info;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      // The caption sits on the title's line, after it: one line above the card, never two.
      Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: <Widget>[
          Semantics(header: true, child: AppSectionHeader(title, info: info)),
          if (caption case final String text) ...<Widget>[
            SizedBox(width: AppSpacing.w4),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption(context.palette).copyWith(color: captionColor ?? context.palette.muted),
              ),
            ),
          ],
        ],
      ),
      SizedBox(height: AppSpacing.h8),
      AppCard(onTap: onTap, child: child),
    ],
  );
}
