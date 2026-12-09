import 'package:material_ui/material_ui.dart';

/// Every colour the app paints, one instance per brightness.
/// Values mirror the design tokens in docs/design/README.md.
final class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.faint,
    required this.line,
    required this.track,
    required this.segment,
    required this.segmentOn,
    required this.chip,
    required this.primary,
    required this.onPrimary,
    required this.accentSoft,
    required this.income,
    required this.incomeSoft,
    required this.danger,
    required this.dash,
    required this.chart,
  });

  /// Faded rows: hidden categories and the like; their label still says why.
  static const double disabledOpacity = 0.5;

  /// QR codes stay dark on white in both themes so every scanner reads them.
  static const Color qrPaper = Color(0xFFFFFFFF);

  static const AppPalette light = AppPalette(
    background: Color(0xFFF7F7F4),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF111418),
    muted: Color(0xFF646B76),
    faint: Color(0xFF8B919B),
    line: Color(0xFFEFEFEA),
    track: Color(0xFFE6E7E1),
    segment: Color(0xFFECEDE8),
    segmentOn: Color(0xFFFFFFFF),
    chip: Color(0xFFF2F2EE),
    primary: Color(0xFFC2410C),
    onPrimary: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFFCEDE3),
    income: Color(0xFF12805C),
    incomeSoft: Color(0xFFE7F4EE),
    danger: Color(0xFFB42318),
    dash: Color(0xFFB8BCC2),
    chart: <Color>[Color(0xFFC2410C), Color(0xFFD9652E), Color(0xFFEE9A6A), Color(0xFFF5BE9B), Color(0xFFFBE3D3)],
  );

  static const AppPalette dark = AppPalette(
    background: Color(0xFF0E1013),
    surface: Color(0xFF181B20),
    ink: Color(0xFFF2F3F0),
    muted: Color(0xFF9AA1AB),
    faint: Color(0xFF7F8690),
    line: Color(0xFF262A30),
    track: Color(0xFF2A2E35),
    segment: Color(0xFF1E2126),
    segmentOn: Color(0xFF33383F),
    chip: Color(0xFF24282E),
    primary: Color(0xFFF2884B),
    onPrimary: Color(0xFF111418),
    accentSoft: Color(0xFF3A2416),
    income: Color(0xFF4CC79A),
    incomeSoft: Color(0xFF15302A),
    danger: Color(0xFFF97066),
    dash: Color(0xFF454A52),
    chart: <Color>[Color(0xFFF2884B), Color(0xFFD46A36), Color(0xFFAE5529), Color(0xFF8A4321), Color(0xFF4A2716)],
  );

  final Color background;
  final Color surface;
  final Color ink;
  final Color muted;
  final Color faint;
  final Color line;
  final Color track;
  final Color segment;
  final Color segmentOn;
  final Color chip;
  final Color primary;
  final Color onPrimary;
  final Color accentSoft;
  final Color income;
  final Color incomeSoft;
  final Color danger;
  final Color dash;

  /// Donut segments, largest category first; the rest fall back to the last.
  final List<Color> chart;

  /// Shadow tint under cards, matched to ink rather than pure black.
  Color get shadow => ink.withValues(alpha: 0.06);

  /// Deeper shadow under the floating bottom bar.
  Color get floatShadow => ink.withValues(alpha: 0.10);

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;

    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      faint: Color.lerp(faint, other.faint, t)!,
      line: Color.lerp(line, other.line, t)!,
      track: Color.lerp(track, other.track, t)!,
      segment: Color.lerp(segment, other.segment, t)!,
      segmentOn: Color.lerp(segmentOn, other.segmentOn, t)!,
      chip: Color.lerp(chip, other.chip, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      income: Color.lerp(income, other.income, t)!,
      incomeSoft: Color.lerp(incomeSoft, other.incomeSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dash: Color.lerp(dash, other.dash, t)!,
      chart: t < 0.5 ? chart : other.chart,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
