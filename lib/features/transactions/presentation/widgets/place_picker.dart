import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/logging/app_logger.dart';
import '../../../../core/permissions/permission_gateway.dart';
import '../../../../core/permissions/permission_guard.dart';
import '../../../../core/platform/location_reader.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_bottom_actions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_presenters.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/transaction_place.dart';
import 'row_value.dart';

/// The location row's value: the place's name, or "None"; a tap opens [PlaceSheet].
class PlaceValue extends StatelessWidget {
  const PlaceValue({super.key, required this.place});

  final TransactionPlace? place;

  @override
  Widget build(BuildContext context) {
    return RowValue(place?.name ?? AppLocalizations.of(context).placeNone, placeholder: place == null);
  }
}

/// Where a transaction was made: typed, or filled in from the phone's location when the user asks for it.
/// The name can be changed after that; clearing it also drops the coordinates.
class PlaceSheet extends ConsumerStatefulWidget {
  const PlaceSheet({super.key, this.current});

  final TransactionPlace? current;

  /// The place inside a record, `(value: null)` for none; null when the sheet is closed without saving.
  static Future<({TransactionPlace? value})?> show(BuildContext context, TransactionPlace? current) =>
      AppSheet(child: PlaceSheet(current: current)).show<({TransactionPlace? value})>(context);

  @override
  ConsumerState<PlaceSheet> createState() => _PlaceSheetState();
}

class _PlaceSheetState extends ConsumerState<PlaceSheet> {
  late final TextEditingController _name = TextEditingController(text: widget.current?.name ?? '');
  late double? _latitude = widget.current?.latitude;
  late double? _longitude = widget.current?.longitude;
  bool _locating = false;

  TransactionPlace? get _place => TransactionPlace.of(_name.text.trim(), _latitude, _longitude);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _typed(String text) => setState(() {
    if (text.trim().isEmpty) _latitude = _longitude = null;
  });

  Future<void> _useCurrent() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String before = _name.text;

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _locating = true);
    try {
      if (!await PermissionGuard.ensure(context, ref, AppPermission.location)) return;
      final LocationFix fix = await LocationReader.current(language: l10n.localeName);

      // What was typed while the phone looked wins over what it found.
      if (!mounted || _name.text != before) return;
      _name.text = fix.name ?? TransactionPlace.pointName(fix.latitude, fix.longitude);
      _latitude = fix.latitude;
      _longitude = fix.longitude;
    } catch (error) {
      // Logged with its stack by the reader.
      if (mounted) AppNotice(message: l10n.placeFailed, kind: AppNoticeKind.error).show(context);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _openMap(TransactionPlace place) async {
    final String point = '${place.latitude},${place.longitude}';
    final Uri link = defaultTargetPlatform == TargetPlatform.iOS
        ? Uri.https('maps.apple.com', '/', <String, String>{'ll': point, 'q': place.name})
        : Uri.parse('geo:$point?q=$point(${Uri.encodeComponent(place.name)})');

    try {
      final bool opened = await launchUrl(link, mode: LaunchMode.externalApplication);

      AppLogger.info(LogFlow.transactions, 'place/openMap', 'map asked to open', <String, Object?>{'opened': opened});
      if (!opened && mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    } catch (error, stackTrace) {
      AppLogger.error(LogFlow.transactions, 'place/openMap', 'could not open the map', error, stackTrace);
      if (mounted) AppNotice(message: AppLocalizations.of(context).commonFailed, kind: AppNoticeKind.error).show(context);
    }
  }

  void _close(TransactionPlace? place) => Navigator.of(context).pop<({TransactionPlace? value})>((value: place));

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TransactionPlace? place = _place;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(l10n.detailPlace, style: AppTypography.title(context.palette)),
        SizedBox(height: AppSpacing.h16),
        // Two lines: an address found by the phone is often longer than one.
        AppTextField(
          controller: _name,
          hint: l10n.placeHint,
          capitalize: true,
          minLines: 1,
          maxLines: 2,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.done,
          onChanged: _typed,
        ),
        SizedBox(height: AppSpacing.h12),
        AppButton(
          label: _locating ? l10n.placeLocating : l10n.placeUseCurrent,
          icon: AppIcons.currentLocation,
          variant: AppButtonVariant.secondary,
          onPressed: _locating ? null : () => unawaited(_useCurrent()),
        ),
        if (place != null && place.hasPoint) ...<Widget>[
          SizedBox(height: AppSpacing.actionGap),
          AppButton(label: l10n.placeOpenMap, icon: AppIcons.place, variant: AppButtonVariant.secondary, onPressed: () => unawaited(_openMap(place))),
        ],
        AppBottomActions(
          inset: false,
          actions: <Widget>[
            if (widget.current != null) AppButton(label: l10n.commonDelete, variant: AppButtonVariant.danger, onPressed: () => _close(null)),
            AppButton(label: l10n.addSave, onPressed: () => _close(place)),
          ],
        ),
      ],
    );
  }
}
