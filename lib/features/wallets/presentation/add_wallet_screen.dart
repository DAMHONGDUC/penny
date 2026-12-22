import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/money_utils.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/widgets/app_form_errors.dart';
import '../../../core/widgets/app_amount_input.dart';
import '../../../core/widgets/app_bottom_actions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_card_section.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../providers.dart';

/// A new source: its name, whether it is a credit card, and for a card what is owed on it now. Pops with the new id.
class AddWalletScreen extends ConsumerStatefulWidget {
  const AddWalletScreen({super.key, this.kind = WalletKind.standard});

  final WalletKind kind;

  @override
  ConsumerState<AddWalletScreen> createState() => _AddWalletScreenState();
}

class _AddWalletScreenState extends ConsumerState<AddWalletScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _owed = TextEditingController();
  late WalletKind _kind = widget.kind;
  bool _showErrors = false;
  final GlobalKey _nameAnchor = GlobalKey();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _owed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool credit = _kind == WalletKind.credit;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: l10n.walletAddTitle, close: true),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                scrollCacheExtent: AppFormErrors.formCache,
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
                children: <Widget>[
                  // The kind decides whether there is an amount; the amount comes first, the name under it.
                  SizedBox(
                    width: double.infinity,
                    child: AppSegmented<WalletKind>(
                      segments: <AppSegment<WalletKind>>[
                        AppSegment<WalletKind>(WalletKind.standard, l10n.walletKindStandard),
                        AppSegment<WalletKind>(WalletKind.credit, l10n.walletKindCredit),
                      ],
                      selected: _kind,
                      onChanged: (WalletKind kind) => setState(() => _kind = kind),
                    ),
                  ),
                  SizedBox(height: AppSpacing.sectionGap),
                  if (credit) ...<Widget>[
                    AppCardSection(
                      title: l10n.walletOwedNow,
                      child: AppAmountRow(label: l10n.walletOwed, controller: _owed, kind: AmountKind.plain),
                    ),
                    SizedBox(height: AppSpacing.sectionGap),
                  ],
                  AppFormErrors.anchor(_nameAnchor),
                  AppCardSection(
                    title: l10n.cardDetails,
                    child: AppRow(
                      label: l10n.walletName,
                      trailing: SizedBox(
                        width: AppSpacing.valueMaxWidth,
                        child: AppTextField(
                          controller: _name,
                          autofocus: true,
                          plain: true,
                          textAlign: TextAlign.end,
                          hint: credit ? l10n.walletNameHintCredit : l10n.walletNameHint,
                          onChanged: (String _) => setState(() {}),
                        ),
                      ),
                    ),
                  ),
                  if (_showErrors && _name.text.trim().isEmpty) ...<Widget>[SizedBox(height: AppSpacing.h8), AppErrorLine(text: l10n.walletNeedName)],
                ],
              ),
            ),
            AppBottomActions(
              actions: <Widget>[AppButton(label: l10n.commonSave, onPressed: _saving ? null : _save)],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = _name.text.trim();

    setState(() => _showErrors = true);
    if (!AppFormErrors.passes(LogFlow.wallets, <AppFormCheck>[(missing: name.isEmpty, key: _nameAnchor)])) return;
    setState(() => _saving = true);
    try {
      final String id = await ref.read(walletRepositoryProvider).add(name: name, kind: _kind, owed: MoneyUtils.parse(_owed.text));

      await AppMotion.success();
      if (!mounted) return;
      AppNotice(message: l10n.walletSaved).show(context);
      context.pop(id);
    } catch (error) {
      // Logged with its stack by the repository.
      if (!mounted) return;
      setState(() => _saving = false);
      AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }
}
