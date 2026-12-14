import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import 'app_controls.dart';
import 'app_primitives.dart';

/// The one card of a detail screen: its title above it, outside the card, then an [AppCard] holding [child].
/// A typed field shows an [AppEditIcon] inside the card, never next to this title; a picked field keeps its chevron.
class AppCardSection extends StatelessWidget {
  const AppCardSection({super.key, required this.title, required this.child, this.onTap});

  final String title;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Semantics(header: true, child: AppSectionHeader(title)),
      SizedBox(height: AppSpacing.h8),
      AppCard(onTap: onTap, child: child),
    ],
  );
}
