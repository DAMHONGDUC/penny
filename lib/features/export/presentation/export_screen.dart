import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_presenters.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../l10n/app_localizations.dart';
import '../../backup/presentation/backup_password_sheet.dart';
import '../../backup/providers.dart';
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';
import '../data/export_service.dart';
import '../domain/csv_export.dart';
import '../domain/export_range.dart';
import '../providers.dart';
import '../../../core/widgets/app_header.dart';

/// Export (14): CSV, PDF or the encrypted backup; for CSV and PDF a range and a plain warning that the file is not encrypted.
class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  static final DateFormat _day = DateFormat('dd/MM/yyyy');

  ExportRange _range = ExportRange.thisMonth;
  _Choice _choice = _Choice.csv;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: l10n.exportTitle, large: true),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.h16),
                children: <Widget>[
                  AppSectionHeader(l10n.exportFormat),
                  SizedBox(height: AppSpacing.h8),
                  for (final _Choice choice in _Choice.values) ...<Widget>[
                    _FormatCard(choice: choice, selected: choice == _choice, onTap: () => setState(() => _choice = choice)),
                    SizedBox(height: AppSpacing.h8),
                  ],
                  // A backup is always everything, so the range only applies to CSV and PDF.
                  if (_choice != _Choice.backup) ...<Widget>[
                    SizedBox(height: AppSpacing.h12),
                    AppSectionHeader(l10n.exportRange),
                    SizedBox(height: AppSpacing.h8),
                    Wrap(
                      spacing: AppSpacing.w8,
                      runSpacing: AppSpacing.h8,
                      children: <Widget>[
                        for (final ExportRange range in ExportRange.values)
                          AppChoiceChip(label: _rangeLabel(l10n, range), selected: range == _range, onTap: () => setState(() => _range = range)),
                      ],
                    ),
                    SizedBox(height: AppSpacing.h16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Padding(
                          padding: EdgeInsets.only(top: AppSpacing.h4),
                          child: AppIcon(AppIcons.warning, size: AppIconSize.small, color: palette.danger),
                        ),
                        SizedBox(width: AppSpacing.w8),
                        Expanded(child: Text(l10n.exportWarning, style: AppTypography.caption(palette))),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.h16),
              child: Column(
                children: <Widget>[
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      label: _choice == _Choice.backup ? l10n.backupExport : l10n.exportButton,
                      icon: AppIcons.export,
                      onPressed: _busy ? null : (_choice == _Choice.backup ? _backup : _export),
                    ),
                  ),
                  SizedBox(height: AppSpacing.h8),
                  Text(l10n.exportWhereHint, textAlign: TextAlign.center, style: AppTypography.caption(palette)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The encrypted .penny file, the same as Settings → Back up.
  Future<void> _backup() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? password = await AppSheet(
      child: BackupPasswordSheet(title: l10n.backupPasswordTitle, body: l10n.backupPasswordBody, confirmLabel: l10n.backupExport),
    ).show<String>(context);

    if (password == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(dataActionsProvider).exportAndShare(password);
      if (mounted) AppNotice(message: l10n.backupDone).show(context);
    } catch (error) {
      // Logged with its stack where it failed.
      if (mounted) AppNotice(message: l10n.backupFailed, kind: AppNoticeKind.error).show(context);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _rangeLabel(AppLocalizations l10n, ExportRange range) => switch (range) {
        ExportRange.thisMonth => l10n.rangeThisMonth,
        ExportRange.lastMonth => l10n.rangeLastMonth,
        ExportRange.threeMonths => l10n.rangeThreeMonths,
        ExportRange.thisYear => l10n.rangeThisYear,
      };

  Future<void> _export() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Wallet> wallets = ref.read(walletsProvider).value ?? const <Wallet>[];
    final DateSpan span = ExportRanges.of(_range, DateTime.now());

    setState(() => _busy = true);
    try {
      final int rows = await ref.read(exportServiceProvider).export(
            range: _range,
            format: _choice == _Choice.pdf ? ExportFormat.pdf : ExportFormat.csv,
            labels: ExportLabels(
              columns: <String>[
                l10n.exportColumnDate,
                l10n.exportColumnKind,
                l10n.exportColumnCategory,
                l10n.exportColumnAmount,
                l10n.exportColumnWallet,
                l10n.exportColumnNote,
              ],
              expense: l10n.addExpense,
              income: l10n.addIncome,
              walletNames: <String, String>{for (final Wallet w in wallets) w.id: w.name},
            ),
            title: l10n.exportReportTitle,
            rangeText: '${_day.format(span.start)} – ${_day.format(span.end.subtract(const Duration(days: 1)))}',
            currencySuffix: l10n.currencySuffix,
          );

      if (mounted) AppNotice(message: rows == 0 ? l10n.exportEmpty : l10n.exportDone, kind: rows == 0 ? AppNoticeKind.error : AppNoticeKind.success).show(context);
    } catch (error) {
      // Logged with its stack by the export service.
      if (mounted) AppNotice(message: l10n.commonFailed, kind: AppNoticeKind.error).show(context);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

enum _Choice { csv, pdf, backup }

/// One format (14): icon, name, what it is for, and a radio mark; the chosen one gets a primary border.
class _FormatCard extends StatelessWidget {
  const _FormatCard({required this.choice, required this.selected, required this.onTap});

  final _Choice choice;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final (IconData icon, String title, String body) = switch (choice) {
      _Choice.csv => (AppIcons.table, l10n.exportCsvTitle, l10n.exportCsvBody),
      _Choice.pdf => (AppIcons.document, l10n.exportPdfTitle, l10n.exportPdfBody),
      _Choice.backup => (AppIcons.shield, l10n.exportBackupTitle, l10n.exportBackupBody),
    };

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: '$title. $body',
      excludeSemantics: true,
      child: Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.r20),
          side: BorderSide(color: selected ? palette.primary : Colors.transparent, width: AppSpacing.w2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.r20),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.w16),
            child: Row(
              children: <Widget>[
                Container(
                  width: AppSpacing.rowIcon,
                  height: AppSpacing.rowIcon,
                  decoration: BoxDecoration(color: palette.chip, borderRadius: BorderRadius.circular(AppSpacing.r12)),
                  child: Center(child: AppIcon(icon, size: AppIconSize.small)),
                ),
                SizedBox(width: AppSpacing.w12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: AppTypography.bodyStrong(palette)),
                      Text(body, style: AppTypography.caption(palette)),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.w8),
                AppIcon(selected ? AppIcons.radioOn : AppIcons.radioOff, color: selected ? palette.primary : palette.faint),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
