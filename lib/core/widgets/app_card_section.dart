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
  const AppCardSection({super.key, required this.title, required this.child, this.onTap, this.caption, this.captionColor, this.info, this.tone});

  final String title;
  final Widget child;
  final VoidCallback? onTap;

  /// A short muted note on its own line under the title, outside the card, such as an amount's cap.
  final String? caption;

  /// The caption's colour; null is muted.
  final Color? captionColor;

  /// The section's explanation, behind an info icon beside the title.
  final AppInfoButton? info;

  /// An amount input's colour: a stroke around the card and a faint wash inside it. Null keeps the plain card.
  final Color? tone;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Semantics(header: true, child: AppSectionHeader(title, info: info)),
      // The caption on a line of its own under the title, still above the card, inset as the title is.
      if (caption case final String text) ...<Widget>[
        SizedBox(height: AppSpacing.h2),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.w4),
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.note(context.palette).copyWith(color: captionColor ?? context.palette.muted),
          ),
        ),
      ],
      SizedBox(height: AppSpacing.h8),
      AppCard(onTap: onTap, outline: tone, color: tone == null ? null : context.palette.amountWash(tone!), child: child),
    ],
  );
}
