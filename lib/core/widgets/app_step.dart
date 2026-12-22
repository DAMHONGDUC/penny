import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Numbered instructions, one line each: the number in a soft circle, then what to do.
class AppSteps extends StatelessWidget {
  const AppSteps(this.steps, {super.key});

  final List<String> steps;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      for (final (int index, String step) in steps.indexed) ...<Widget>[
        if (index > 0) SizedBox(height: AppSpacing.h12),
        _Step(number: index + 1, text: step),
      ],
    ],
  );
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: AppSpacing.w24,
          height: AppSpacing.w24,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: palette.accentSoft, shape: BoxShape.circle),
          child: Text('$number', style: AppTypography.captionStrong(palette).copyWith(color: palette.primary)),
        ),
        SizedBox(width: AppSpacing.w12),
        Expanded(child: Text(text, style: AppTypography.body(palette))),
      ],
    );
  }
}
