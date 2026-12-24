import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers.dart';

/// Asks for the location as soon as the tabs show: past the welcome pages and the lock, before any transaction is made.
class LocationAsk extends ConsumerStatefulWidget {
  const LocationAsk({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LocationAsk> createState() => _LocationAskState();
}

class _LocationAskState extends ConsumerState<LocationAsk> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      if (mounted) unawaited(ref.read(askLocationProvider.future));
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
