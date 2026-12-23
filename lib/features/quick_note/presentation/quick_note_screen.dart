import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/permissions/permission_gateway.dart';
import '../../../core/permissions/permission_guard.dart';
import '../../../core/platform/voice_input.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_info_sheet.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_tag_pill.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../ai/providers.dart';
import '../../bill_scan/providers.dart';
import '../../categories/domain/entities/category.dart';
import '../../transactions/domain/entities/add_prefill.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';
import '../../wallets/domain/wallet_group.dart';
import '../../wallets/providers.dart';
import '../data/quick_note_reader.dart';
import '../domain/note_card.dart';
import '../providers.dart';
import 'note_review_card.dart';

/// One sentence and the cards it gave; [cards] is null while it is read, and empty when it was not clear.
class _Exchange {
  _Exchange(this.text);

  final String text;
  List<NoteDraft>? cards;
}

/// Before the first sentence: what to write, with examples to tap.
class _Welcome extends StatelessWidget {
  const _Welcome({required this.onExample});

  final ValueChanged<String> onExample;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppEmptyState(icon: AppIcons.quickNote, title: l10n.quickNoteEmptyTitle, body: l10n.quickNoteEmptyBody),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.w8,
                runSpacing: AppSpacing.h8,
                children: <Widget>[
                  for (final String example in <String>[l10n.quickNoteExampleOne, l10n.quickNoteExampleTwo, l10n.quickNoteExampleThree])
                    AppChoiceChip(label: example, selected: false, onTap: () => onExample(example)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExchangeView extends StatelessWidget {
  const _ExchangeView({super.key, required this.exchange, required this.walletName, required this.onSave, required this.onEdit, required this.onOpen});

  final _Exchange exchange;
  final String? walletName;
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
            NoteReviewCard(
              key: ObjectKey(draft),
              draft: draft,
              walletName: walletName,
              onSave: () => onSave(draft),
              onEdit: () => onEdit(draft),
              onOpen: () => onOpen(draft),
            ),
          ],
      ],
    );
  }
}

/// One box right above the keyboard: the camera, the sentence and Send share its fill and its focus ring.
class _InputBar extends StatelessWidget {
  const _InputBar({required this.controller, required this.focusNode, required this.onSend, required this.onSpeak, required this.listening, required this.onCamera});

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;

  /// Starts listening, or stops it; null where the phone cannot listen.
  final VoidCallback? onSpeak;
  final bool listening;

  /// Null where bills cannot be read.
  final VoidCallback? onCamera;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
      child: ListenableBuilder(
        listenable: focusNode,
        builder: (BuildContext _, Widget? row) {
          return Container(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.w4),
            decoration: BoxDecoration(
              color: palette.chip,
              borderRadius: BorderRadius.circular(AppSpacing.r24),
              border: Border.all(color: focusNode.hasFocus || listening ? palette.primary : palette.chip),
            ),
            child: row,
          );
        },
        child: Row(
          // The buttons stay on the last line while the sentence grows.
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            if (onCamera case final VoidCallback open) _BarButton(icon: AppIcons.camera, label: l10n.homeQuickBill, color: palette.muted, onTap: open) else SizedBox(width: AppSpacing.w12),
            Expanded(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: AppSpacing.touchTarget),
                child: Align(
                  heightFactor: 1,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.w4, vertical: AppSpacing.h8),
                    child: AppTextField(
                      controller: controller,
                      focusNode: focusNode,
                      plain: true,
                      autofocus: true,
                      hint: listening ? l10n.quickNoteListening : l10n.quickNoteHint,
                      minLines: 1,
                      maxLines: 4,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.send,
                      inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(QuickNoteScreen.maxLength)],
                      onSubmitted: (String _) => onSend(),
                    ),
                  ),
                ),
              ),
            ),
            // One place at the end: the microphone while the box is empty, Send once there is something to send.
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (BuildContext _, TextEditingValue value, Widget? _) {
                return switch (onSpeak) {
                  final VoidCallback stop when listening => _BarButton(icon: AppIcons.stop, label: l10n.quickNoteStopSpeaking, color: palette.primary, onTap: stop),
                  final VoidCallback speak when value.text.trim().isEmpty => _BarButton(icon: AppIcons.mic, label: l10n.quickNoteSpeak, color: palette.primary, onTap: speak),
                  _ => _BarButton(icon: AppIcons.send, label: l10n.quickNoteSend, color: palette.primary, onTap: onSend),
                };
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// A bare icon inside the input box: no circle of its own, so the box reads as one.
class _BarButton extends StatelessWidget {
  const _BarButton({required this.icon, required this.label, required this.color, required this.onTap});

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: AppSpacing.touchTarget / 2,
        child: SizedBox.square(
          dimension: AppSpacing.touchTarget,
          child: Center(child: AppIcon(icon, color: color)),
        ),
      ),
    );
  }
}
