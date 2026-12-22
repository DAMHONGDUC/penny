import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/permissions/permission_gateway.dart';
import '../../../core/permissions/permission_guard.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_info_sheet.dart';
import '../../../core/widgets/app_primitives.dart';
import '../../../core/widgets/app_wheel_picker_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/log_reminder.dart';
import '../providers.dart';

/// The daily nudges to write down spending: one master switch, then each part of the day's own time and switch.
/// Each change saves at once.
class LogReminderScreen extends ConsumerWidget {
  const LogReminderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final LogReminder reminder = ref.watch(logReminderProvider);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppHeaderBar(title: l10n.logRemindTitle, large: true),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.h8, AppSpacing.gutter, AppSpacing.h32),
          children: <Widget>[
            AppSectionHeader(l10n.logRemindTimes, info: AppInfoButton(title: l10n.logRemindTitle, message: l10n.logRemindInfo)),
            SizedBox(height: AppSpacing.h8),
            AppCard(
              child: Column(
                children: <Widget>[
                  AppRow(
                    label: l10n.logRemindOn,
                    emphasized: true,
                    trailing: AppSwitch(value: reminder.on, semanticLabel: l10n.logRemindOn, onChanged: (bool on) => _setOn(context, ref, reminder, on)),
                  ),
                  const AppDivider(),
                  AppDimmed(
                    enabled: reminder.on,
                    child: Column(
                      children: <Widget>[
                        for (final LogSlot slot in LogSlot.values) ...<Widget>[
                          if (slot != LogSlot.values.first) const AppDivider(),
                          _SlotRow(slot: slot, reminder: reminder),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Turning the nudges on asks for permission; each part of the day keeps its own switch and time either way.
  Future<void> _setOn(BuildContext context, WidgetRef ref, LogReminder reminder, bool on) async {
    await ref.read(logReminderProvider.notifier).save(reminder.copyWith(on: on));
    if (on && context.mounted) await PermissionGuard.ensure(context, ref, AppPermission.notifications);
  }
}

/// One part of the day: a tap on the row picks its time in a sheet, the switch turns only it off.
class _SlotRow extends ConsumerWidget {
  const _SlotRow({required this.slot, required this.reminder});

  final LogSlot slot;
  final LogReminder reminder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = context.palette;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final LogNudge nudge = reminder.of(slot);
    final TimeOfDay time = TimeOfDay(hour: nudge.minutes ~/ 60, minute: nudge.minutes % 60);
    final String label = switch (slot) {
      LogSlot.morning => l10n.logRemindMorning,
      LogSlot.noon => l10n.logRemindNoon,
      LogSlot.evening => l10n.logRemindEvening,
    };

    return AppRow(
      label: label,
      emphasized: true,
      onTap: () => _pickTime(context, ref, label, time),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            MaterialLocalizations.of(context).formatTimeOfDay(time, alwaysUse24HourFormat: true),
            style: AppTypography.bodyStrong(palette).copyWith(fontFeatures: AppTypography.tabular, color: nudge.on ? palette.ink : palette.muted),
          ),
          SizedBox(width: AppSpacing.w12),
          AppSwitch(
            value: nudge.on,
            semanticLabel: label,
            onChanged: (bool on) => ref.read(logReminderProvider.notifier).save(reminder.withNudge(slot, (on: on, minutes: nudge.minutes))),
          ),
        ],
      ),
    );
  }

  /// A picked time also turns that part of the day on: choosing when means wanting it.
  Future<void> _pickTime(BuildContext context, WidgetRef ref, String title, TimeOfDay initial) async {
    final TimeOfDay? picked = await AppWheelPickerSheet.time(context, title: title, initial: initial);

    if (picked == null) return;
    await ref.read(logReminderProvider.notifier).save(ref.read(logReminderProvider).withNudge(slot, (on: true, minutes: picked.hour * 60 + picked.minute)));
  }
}
