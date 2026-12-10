import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePicker, CupertinoDatePickerMode;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/amount_input_formatter.dart';
import '../../../../core/utils/money_utils.dart';
import '../../../../core/utils/month_utils.dart';
import '../../../../core/widgets/app_bottom_actions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_controls.dart';
import '../../../../core/widgets/app_presenters.dart';
import '../../../../core/widgets/app_primitives.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/enums/category_enums.dart';
import '../../../categories/presentation/category_grid.dart';
import '../../../categories/providers.dart';
import '../../domain/entities/transaction_record.dart';

/// One sheet per editable field of a transaction; each returns the new value, or null when cancelled.
abstract final class TransactionEditSheets {
  static Future<int?> amount(BuildContext context, int current) =>
      AppSheet(child: _AmountEditor(current: current)).show<int>(context);

  static Future<Category?> category(BuildContext context, TransactionRecord record) =>
      AppSheet(child: _CategoryEditor(record: record)).show<Category>(context);

  static Future<String?> wallet(BuildContext context, List<Wallet> wallets, String current) =>
      AppSheet(child: _WalletEditor(wallets: wallets, current: current)).show<String>(context);

  static Future<DateTime?> when(BuildContext context, DateTime current) =>
      AppSheet(child: _WhenEditor(current: current)).show<DateTime>(context);

  static Future<String?> note(BuildContext context, String current) =>
      AppSheet(child: _NoteEditor(current: current)).show<String>(context);
}

/// Title, the editor, then Cancel and Save pinned under it.
class _EditFrame extends StatelessWidget {
  const _EditFrame({required this.title, required this.child, required this.onSave});

  /// Share of the screen the sheet may take before its body scrolls.
  static const double maxHeightFactor = 0.85;

  final String title;
  final Widget child;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(title, style: AppTypography.title(palette)),
          SizedBox(height: AppSpacing.h16),
          Flexible(child: SingleChildScrollView(child: child)),
          AppBottomActions(
            inset: false,
            actions: <Widget>[
              AppButton(label: l10n.commonCancel, variant: AppButtonVariant.secondary, onPressed: () => Navigator.of(context).pop()),
              AppButton(label: l10n.commonSave, onPressed: onSave),
            ],
          ),
        ],
      ),
    );
  }
}

class _AmountEditor extends StatefulWidget {
  const _AmountEditor({required this.current});

  final int current;

  @override
  State<_AmountEditor> createState() => _AmountEditorState();
}

class _AmountEditorState extends State<_AmountEditor> {
  late final TextEditingController _amount = TextEditingController(text: MoneyUtils.format(widget.current));

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int amount = MoneyUtils.parse(_amount.text) ?? 0;

    return _EditFrame(
      title: l10n.editAmountTitle,
      onSave: amount == 0 ? null : () => Navigator.of(context).pop(amount),
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              IntrinsicWidth(
                child: AppTextField(
                  controller: _amount,
                  autofocus: true,
                  plain: true,
                  textAlign: TextAlign.center,
                  hint: '0',
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[AmountInputFormatter()],
                  style: AppTypography.display(palette).copyWith(fontFeatures: AppTypography.tabular),
                  onChanged: (String _) => setState(() {}),
                ),
              ),
              SizedBox(width: AppSpacing.w4),
              Text(l10n.currencySuffix, style: AppTypography.title(palette).copyWith(color: palette.muted)),
            ],
          ),
          if (amount == 0) ...<Widget>[SizedBox(height: AppSpacing.h4), AppErrorLine(text: l10n.addAmountMissing)],
        ],
      ),
    );
  }
}

