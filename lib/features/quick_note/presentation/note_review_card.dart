import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_formats.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/widgets/app_amount_input.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_status_pill.dart';
import '../../../core/widgets/app_tag_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/domain/entities/category.dart';
import '../../categories/domain/enums/category_enums.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../domain/note_card.dart';

/// A card on screen: what was read, as corrected in the edit sheet, and the transaction once saved.
class NoteDraft {
  NoteDraft(this.card, this.amount) : title = card.entry.title, category = card.category;

  final NoteCard card;
  int amount;
  String title;
  Category? category;

  /// The source picked for this one; null follows the default.
  String? walletId;

  /// The user chose [category] in the sheet.
  bool categoryPicked = false;

  CategoryKind get kind => category?.kind ?? card.entry.kind;
  bool saving = false;
  TransactionRecord? saved;
}

/// One transaction to check: its title and amount, where it goes, then Edit and Save; saved, it says so and opens the detail.
class NoteReviewCard extends StatelessWidget {
  const NoteReviewCard({super.key, required this.draft, required this.walletName, required this.onSave, required this.onEdit, required this.onOpen});

  /// How much of the chat's width a card takes.
  static const double widthShare = 0.85;

  final NoteDraft draft;

  /// The source it will be saved on.
  final String? walletName;
  final VoidCallback onSave;
  final VoidCallback onEdit;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TransactionRecord? saved = draft.saved;
    final NoteCard card = draft.card;
    final bool income = saved?.isIncome ?? draft.kind == CategoryKind.income;
    final String category = saved?.categoryName ?? draft.category?.name ?? '';
    final String icon = saved?.categoryIcon ?? draft.category?.iconKey ?? '';
    final int? tone = saved == null ? draft.category?.tone : saved.categoryTone;
    final String title = saved?.title ?? draft.title;
    final DateTime at = saved?.occurredAt ?? card.entry.at;
    final int amount = saved?.amount ?? draft.amount;
    final AmountKind kind = AmountKind.of(income: income);
    final String day = DateUtils.isSameDay(at, DateTime.now()) ? '${l10n.addToday} · ${AppDateFormats.time.format(at)}' : AppDateFormats.dayTime.format(at);

    // Three lines: what and how much; where it goes and when; the actions.
    return AppCard(
      child: Padding(
        padding: EdgeInsets.fromLTRB(AppSpacing.w16, AppSpacing.h12, AppSpacing.w16, AppSpacing.h8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // The mark follows the title, and drops under a long one.
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.w8,
                    runSpacing: AppSpacing.h4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(title.isEmpty ? category : title, style: AppTypography.bodyStrong(palette)),
                      if (card.byGemini) AppTagPill(label: l10n.quickNoteAiTag, icon: AppIcons.quickNote),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.w12),
                Text(
                  '${MoneyUtils.signed(amount, isIncome: income)} ${l10n.currencySuffix}',
                  style: AppTypography.bodyStrong(palette).copyWith(color: kind.color(palette), fontFeatures: AppTypography.tabular),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.h4),
            Row(
              children: <Widget>[
                AppIcon(AppIcons.forCategory(icon), size: AppIconSize.small, color: palette.categoryColor(icon, tone: tone)),
                SizedBox(width: AppSpacing.w8),
                // Wraps rather than cuts the day or the source short.
                Expanded(child: Text(<String>[if (title.isNotEmpty) category, day, if (saved == null) ?walletName].join(' · '), style: AppTypography.caption(palette))),
              ],
            ),
            SizedBox(height: AppSpacing.h8),
            if (saved == null)
              Row(
                children: <Widget>[
                  Expanded(child: AppButton(label: l10n.commonEdit, size: AppButtonSize.small, variant: AppButtonVariant.secondary, onPressed: onEdit)),
                  SizedBox(width: AppSpacing.actionGap),
                  Expanded(child: AppButton(label: l10n.commonSave, size: AppButtonSize.small, onPressed: draft.saving ? null : onSave)),
                ],
              )
            else
              Row(
                children: <Widget>[
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AppStatusPill(label: l10n.quickNoteSaved, kind: AppStatusKind.success),
                    ),
                  ),
                  TextButton(
                    onPressed: onOpen,
                    child: Text(l10n.quickNoteOpen, style: AppTypography.captionStrong(palette).copyWith(color: palette.primary)),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
