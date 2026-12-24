import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';

/// The voice as it is heard: bars as tall as it is loud, coming in from the right and moving left; dots in silence.
/// It rests once everything on it is silent. With Reduce Motion the bars stay in place and only show how loud it is now.
class VoiceWave extends StatefulWidget {
  const VoiceWave({super.key, required this.level});

  /// 0 to 1, as the microphone reports it.
  final ValueListenable<double> level;

  @override
  State<VoiceWave> createState() => _VoiceWaveState();
}

class _VoiceWaveState extends State<VoiceWave> with SingleTickerProviderStateMixin {
  /// How long a bar takes to move one place, and the most bars any box is wide enough for.
  static const Duration _step = Duration(milliseconds: 60);
  static const int _most = 240;

  /// Below this it is the room, not a voice.
  static const double _silence = 0.06;

  /// How much of the way to the new level one step goes: the microphone reports in jumps.
  static const double _follow = 0.6;

  late final Ticker _ticker = createTicker(_tick);
  final _Bars _bars = _Bars();
  Duration _stepped = Duration.zero;
  bool _reduced = false;

  @override
  void initState() {
    super.initState();
    widget.level.addListener(_hear);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = AppMotion.reduced(context);
    if (_reduced) _ticker.stop();
  }

  @override
  void didUpdateWidget(VoiceWave old) {
    super.didUpdateWidget(old);
    if (old.level == widget.level) return;
    old.level.removeListener(_hear);
    widget.level.addListener(_hear);
  }

  @override
  void dispose() {
    widget.level.removeListener(_hear);
    _ticker.dispose();
    _bars.dispose();
    super.dispose();
  }

  double get _heard => widget.level.value < _silence ? 0 : widget.level.value.clamp(0, 1).toDouble();

  void _hear() {
    if (_reduced) return _bars.hold(_heard);
    if (_ticker.isActive || _heard == 0) return;
    _stepped = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    while (elapsed - _stepped >= _step) {
      _stepped += _step;
      final double last = _bars.levels.lastOrNull ?? 0;
      final double next = last + (_heard - last) * _follow;

      _bars.add(next < _silence ? 0 : next, most: _most);
    }
    _bars.moveTo((elapsed - _stepped).inMicroseconds / _step.inMicroseconds);
    if (_bars.silent && _heard == 0) _ticker.stop();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          height: AppSpacing.h20,
          width: double.infinity,
          child: CustomPaint(painter: _WavePainter(_bars, color: context.palette.primary)),
        ),
      ),
    );
  }
}

/// The levels on screen, newest last, and how far they have moved towards the next place.
class _Bars extends ChangeNotifier {
  final List<double> levels = <double>[];
  double shift = 0;

  /// Set with Reduce Motion: every bar shows this one level.
  double? held;

  bool get silent => levels.every((double level) => level == 0);

  void add(double level, {required int most}) {
    levels.add(level);
    if (levels.length > most) levels.removeAt(0);
  }

  void moveTo(double value) {
    shift = value;
    notifyListeners();
  }

  void hold(double level) {
    if (held == level) return;
    held = level;
    notifyListeners();
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.bars, {required this.color}) : super(repaint: bars);

  final _Bars bars;
  final Color color;

  static const double _width = 2;
  static const double _place = 4;

  /// Silence is a pale dot; the left edge fades over this share of the width.
  static const double _pale = 0.35;
  static const double _fade = 0.25;

  @override
  void paint(Canvas canvas, Size size) {
    final int count = (size.width / _place).ceil() + 1;
    final Paint paint = Paint();

    canvas.clipRect(Offset.zero & size);
    for (int back = 0; back < count; back++) {
      final int index = bars.levels.length - 1 - back;
      final double level = bars.held ?? (index < 0 ? 0 : bars.levels[index]);
      final double x = size.width - _width / 2 - (back + (bars.held == null ? bars.shift - 1 : 0)) * _place;
      final double height = _width + (size.height - _width) * level;
      final double edge = (x / (size.width * _fade)).clamp(0, 1).toDouble();

      paint.color = color.withValues(alpha: edge * math.min(1, _pale + level * 2));
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, size.height / 2), width: _width, height: height), const Radius.circular(_width / 2)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.bars != bars || old.color != color;
}
