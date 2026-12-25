import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import 'category_tone.dart';

/// Every colour the app paints, one instance per brightness; values mirror the tokens in docs/design/README.md.
/// The kit paints from [SDTheme]'s colours; the ones declared here are Penny's own.
final class AppPalette extends SDTheme {
  const AppPalette({
    required super.background,
    required super.surface,
    required super.ink,
    required super.muted,
    required super.faint,
    required super.hint,
    required super.line,
    required super.track,
    required super.segment,
    required super.segmentOn,
    required super.chip,
    required super.primary,
    required super.onPrimary,
    required super.accentSoft,
    required Color income,
    required Color incomeSoft,
    required super.danger,
    required this.dash,
    required this.expense,
    required Color fixedBill,
    required this.chart,
    required this.categoryColors,
  }) : super(success: income, successSoft: incomeSoft, warning: fixedBill, glassLight: onBrand, fontFamily: typeface);

  /// The one font, bundled in assets/fonts.
  static const String typeface = 'BeVietnamPro';

  /// Faded rows: hidden categories and the like; their label still says why.
  static const double disabledOpacity = SDTheme.disabledOpacity;

  /// A small dark badge laid over a photo, such as the zoom mark on a bill thumbnail.
  static const double badgeOpacity = 0.6;

  /// QR codes stay dark on white in both themes so every scanner reads them.
  static const Color qrPaper = Color(0xFFFFFFFF);

  // Payment brands, the same in light and dark: their marks keep the colours people know from the bank's own app.
  static const Color applePayBlack = Color(0xFF000000);
  static const Color onBrand = Color(0xFFFFFFFF);
  static const Color qrInk = Color(0xFF000000);

  // A pure white page; cards (also white) read through a hairline (see AppCard); nothing casts a shadow.
  static const AppPalette light = AppPalette(
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF111418),
    muted: Color(0xFF646B76),
    faint: Color(0xFF8B919B),
    hint: Color(0xFFAEB3BA),
    line: Color(0xFFEFEFEA),
    track: Color(0xFFE6E7E1),
    segment: Color(0xFFE4E5DF),
    segmentOn: Color(0xFFFFFFFF),
    chip: Color(0xFFE9EAE5),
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
    categoryColors: <Color>[
      Color(0xFFC2410C),
      Color(0xFF1D4ED8),
      Color(0xFFBE185D),
      Color(0xFF6D28D9),
      Color(0xFF9A5B05),
      Color(0xFFB42318),
      Color(0xFF0F766E),
      Color(0xFF12805C),
      Color(0xFF4B5563),
      Color(0xFF0369A1),
      Color(0xFF4D7C0F),
      Color(0xFF4338CA),
      Color(0xFFE11D48),
      Color(0xFF92400E),
      Color(0xFF0E7490),
      Color(0xFFA21CAF),
    ],
  );

  static const AppPalette dark = AppPalette(
    background: Color(0xFF0B0D10),
    surface: Color(0xFF1C1F25),
    ink: Color(0xFFF2F3F0),
    muted: Color(0xFF9AA1AB),
    faint: Color(0xFF7F8690),
    hint: Color(0xFF5C626B),
    line: Color(0xFF2A2E35),
    track: Color(0xFF2A2E35),
    segment: Color(0xFF24282E),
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
    categoryColors: <Color>[
      Color(0xFFF2884B),
      Color(0xFF7FA8F5),
      Color(0xFFF08CB9),
      Color(0xFFB59DF5),
      Color(0xFFEFC35A),
      Color(0xFFF58C84),
      Color(0xFF5ECFC3),
      Color(0xFF4CC79A),
      Color(0xFFAEB4BE),
      Color(0xFF6CC3F2),
      Color(0xFFA6D45F),
      Color(0xFF9EA6F7),
      Color(0xFFF7849C),
      Color(0xFFD9A36B),
      Color(0xFF5CC8DB),
      Color(0xFFE39BEF),
    ],
  );

  final Color dash;

  /// Amount colours (owner's rule): money out red, money in [income] green, a fixed bill payment yellow.
  final Color expense;

  /// Money in is the kit's success green.
  Color get income => success;
  Color get incomeSoft => successSoft;

  /// A fixed bill payment is the kit's warning yellow, so the app keeps one yellow.
  Color get fixedBill => warning;

  /// Donut segments, largest category first; the rest fall back to the last.
  final List<Color> chart;

  /// The ring of a focused input: the accent, a step softer, seen in light and dark.
  Color get focusBorder => chart[2];

  /// One colour per [CategoryTones] index: the category's icon, and its slice in charts.
  final List<Color> categoryColors;

  /// [tone] is the colour the user picked for the category, from [categoryColors] or any ARGB one; null follows [iconKey].
  Color categoryColor(String iconKey, {int? tone}) => CategoryTones.isCustom(tone) ? Color(tone!) : categoryColors[CategoryTones.resolve(iconKey, tone)];

  /// A mark that reads on [fill], whatever colour the user picked: the darker or the lighter of ink and background.
  Color markOn(Color fill) {
    final bool inkIsLight = ink.computeLuminance() > background.computeLuminance();
    final bool lightFill = ThemeData.estimateBrightnessForColor(Color.alphaBlend(fill, surface)) == Brightness.light;

    return lightFill == inkIsLight ? background : ink;
  }

  /// The colour of an amount; the sign and the fixed bill icon say the same without colour.
  Color amountColor({required bool income, bool fixedBill = false}) => income ? this.income : (fixedBill ? this.fixedBill : expense);

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(covariant SDTheme? other, double t) {
    if (other is! AppPalette) return this;

    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      faint: Color.lerp(faint, other.faint, t)!,
      hint: Color.lerp(hint, other.hint, t)!,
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
      categoryColors: <Color>[
        for (int i = 0; i < categoryColors.length; i++) Color.lerp(categoryColors[i], other.categoryColors[i], t)!,
      ],
    );
  }
}

extension AppPaletteContext on BuildContext {
  /// Registered under the kit's type, so its widgets and the app's read one instance.
  AppPalette get palette => sdTheme as AppPalette;
}
