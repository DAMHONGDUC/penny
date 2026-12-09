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
import '../../transactions/domain/entities/transaction_record.dart';
import '../../transactions/providers.dart';
import '../data/export_service.dart';
import '../domain/csv_export.dart';
import '../domain/export_range.dart';
import '../providers.dart';

/// Export (PLAN.md §3): a range, CSV or PDF, and a plain warning that the file is not encrypted.
class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  static final DateFormat _day = DateFormat('dd/MM/yyyy');

  ExportRange _range = ExportRange.thisMonth;
  ExportFormat _format = ExportFormat.csv;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        surfaceTintColor: Colors.transparent,
        title: Text(l10n.exportTitle, style: AppTypography.bodyStrong(palette)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: AppSpacing.h8),
          children: <Widget>[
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
            SizedBox(height: AppSpacing.sectionGap),
            AppSectionHeader(l10n.exportFormat),
            SizedBox(height: AppSpacing.h8),
            AppSegmented<ExportFormat>(
              segments: const <AppSegment<ExportFormat>>[AppSegment<ExportFormat>(ExportFormat.csv, 'CSV'), AppSegment<ExportFormat>(ExportFormat.pdf, 'PDF')],
              selected: _format,
              onChanged: (ExportFormat format) => setState(() => _format = format),
            ),
            SizedBox(height: AppSpacing.sectionGap),
            AppCard(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.w16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    AppIcon(AppIcons.warning, color: palette.danger),
                    SizedBox(width: AppSpacing.w12),
                    Expanded(child: Text(l10n.exportWarning, style: AppTypography.caption(palette))),
                  ],
                ),
              ),
            ),
            SizedBox(height: AppSpacing.h24),
            SizedBox(width: double.infinity, child: AppButton(label: l10n.exportButton, icon: AppIcons.export, onPressed: _busy ? null : _export)),
          ],
        ),
      ),
    );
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
            format: _format,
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
