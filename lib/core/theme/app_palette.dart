import 'package:material_ui/material_ui.dart';

import 'category_tone.dart';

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
    required this.expense,
    required this.fixedBill,
    required this.chart,
    required this.categoryTones,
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
    expense: Color(0xFFC0281C),
    fixedBill: Color(0xFFA35A06),
    chart: <Color>[Color(0xFFC2410C), Color(0xFFD9652E), Color(0xFFEE9A6A), Color(0xFFF5BE9B), Color(0xFFFBE3D3)],
    categoryTones: <CategoryTone>[
      CategoryTone(Color(0xFFFDEBDD), Color(0xFFC2410C)),
      CategoryTone(Color(0xFFE5EEFD), Color(0xFF1D4ED8)),
      CategoryTone(Color(0xFFFCE7F1), Color(0xFFBE185D)),
      CategoryTone(Color(0xFFEFE9FD), Color(0xFF6D28D9)),
      CategoryTone(Color(0xFFFDF3D7), Color(0xFF9A5B05)),
      CategoryTone(Color(0xFFFDEAE8), Color(0xFFB42318)),
      CategoryTone(Color(0xFFE0F4F2), Color(0xFF0F766E)),
      CategoryTone(Color(0xFFE7F4EE), Color(0xFF12805C)),
      CategoryTone(Color(0xFFF0F1EE), Color(0xFF4B5563)),
    ],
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
    expense: Color(0xFFF97066),
    fixedBill: Color(0xFFF2C55C),
    chart: <Color>[Color(0xFFF2884B), Color(0xFFD46A36), Color(0xFFAE5529), Color(0xFF8A4321), Color(0xFF4A2716)],
    categoryTones: <CategoryTone>[
      CategoryTone(Color(0xFF3A2416), Color(0xFFF2884B)),
      CategoryTone(Color(0xFF172338), Color(0xFF7FA8F5)),
      CategoryTone(Color(0xFF381A2A), Color(0xFFF08CB9)),
      CategoryTone(Color(0xFF271D3F), Color(0xFFB59DF5)),
      CategoryTone(Color(0xFF342910), Color(0xFFEFC35A)),
      CategoryTone(Color(0xFF3A1B1B), Color(0xFFF58C84)),
      CategoryTone(Color(0xFF11302D), Color(0xFF5ECFC3)),
      CategoryTone(Color(0xFF15302A), Color(0xFF4CC79A)),
      CategoryTone(Color(0xFF24282E), Color(0xFFAEB4BE)),
    ],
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

  /// Amount colours (owner's rule): money out red, money in [income] green, a fixed bill payment yellow.
  final Color expense;
  final Color fixedBill;

  /// Donut segments, largest category first; the rest fall back to the last.
  final List<Color> chart;

  /// One tone per [CategoryTones] index, so category icons are told apart at a glance.
  final List<CategoryTone> categoryTones;

  CategoryTone toneFor(String iconKey) => categoryTones[CategoryTones.indexOf(iconKey)];

  /// Shadow tint under cards, matched to ink rather than pure black.
  /// The colour of an amount; the sign and the fixed bill icon say the same without colour.
  Color amountColor({required bool income, bool fixedBill = false}) => income ? this.income : (fixedBill ? this.fixedBill : expense);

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
      expense: Color.lerp(expense, other.expense, t)!,
      fixedBill: Color.lerp(fixedBill, other.fixedBill, t)!,
      chart: t < 0.5 ? chart : other.chart,
      categoryTones: <CategoryTone>[
        for (int i = 0; i < categoryTones.length; i++) CategoryTone.lerp(categoryTones[i], other.categoryTones[i], t),
      ],
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
