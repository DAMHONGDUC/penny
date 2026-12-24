import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/note_draft.dart';
import '../domain/note_message.dart';
import 'note_review_card.dart';

/// One sentence and Penny's reply to it, under its day when it is the first of one.
class NoteExchangeView extends StatelessWidget {
  const NoteExchangeView({super.key, this.day, required this.exchange, required this.walletName, required this.onSave, required this.onEdit, required this.onOpen});

  /// The day heading above the sentence; null within a day.
  final String? day;
  final NoteMessage exchange;
  final String? Function(NoteDraft draft) walletName;
  final ValueChanged<NoteDraft> onSave;
  final ValueChanged<NoteDraft> onEdit;
  final ValueChanged<NoteDraft> onOpen;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final List<NoteDraft>? cards = exchange.cards;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (day case final String day) ...<Widget>[
          Center(child: Text(day, style: AppTypography.caption(palette))),
          SizedBox(height: AppSpacing.h12),
        ],
        // What the user wrote, on their side of the chat.
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Container(
            margin: EdgeInsetsDirectional.only(start: AppSpacing.h48),
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.w16, vertical: AppSpacing.h12),
            decoration: BoxDecoration(color: palette.accentSoft, borderRadius: BorderRadius.circular(AppSpacing.r20)),
            child: Text(exchange.text, style: AppTypography.body(palette)),
          ),
        ),
        SizedBox(height: AppSpacing.h12),
        if (cards == null)
          Row(
            children: <Widget>[
              const AppLoading(),
              SizedBox(width: AppSpacing.w8),
              Text(AppLocalizations.of(context).quickNoteReading, style: AppTypography.caption(palette)),
            ],
          )
        else if (cards.isEmpty)
          Text(AppLocalizations.of(context).quickNoteUnclear, style: AppTypography.body(palette).copyWith(color: palette.muted))
        else
          for (final (int index, NoteDraft draft) in cards.indexed) ...<Widget>[
            if (index > 0) SizedBox(height: AppSpacing.h12),
            // Penny's reply sits on its own side, short of the full width.
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: NoteReviewCard.widthShare,
              child: NoteReviewCard(
                key: ObjectKey(draft),
                draft: draft,
                walletName: walletName(draft),
                onSave: () => onSave(draft),
                onEdit: () => onEdit(draft),
                onOpen: () => onOpen(draft),
              ),
            ),
          ],
      ],
    );
  }
}
