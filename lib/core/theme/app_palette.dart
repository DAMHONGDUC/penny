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
    required this.hint,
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
    required this.categoryColors,
  });

  /// Faded rows: hidden categories and the like; their label still says why.
  static const double disabledOpacity = 0.5;

  /// A small dark badge laid over a photo, such as the zoom mark on a bill thumbnail.
  static const double badgeOpacity = 0.6;

  /// A soft wash of a category's colour behind its icon in a list row.
  static const double washOpacity = 0.12;

  /// The faint tint of an amount input's card in its amount's colour: enough to tell Chi from Thu, never read as colour.
  static const double amountWashOpacity = 0.04;

  /// The deeper tint of an amount card while its amount is typed, over its resting wash.
  static const double amountFocusOpacity = 0.12;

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

  final Color background;
  final Color surface;
  final Color ink;
  final Color muted;
  final Color faint;

  /// A text field's placeholder: a step further from the ink than [faint], so it never reads as typed text.
  final Color hint;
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

  /// A card's surface faintly washed with [tone], such as an amount input's card in its amount's colour.
  Color amountWash(Color tone) => Color.alphaBlend(tone.withValues(alpha: amountWashOpacity), surface);

  /// The warning yellow, such as the amount cap under an amount's title: the fixed-bill yellow, so the app keeps one yellow.
  Color get warning => fixedBill;

  /// The faint wash over a card, row or tile while it is pressed (AppTheme turns the ripple off).
  Color get pressed => ink.withValues(alpha: 0.04);


  bool get _light => background.computeLuminance() > 0.5;

  /// Liquid Glass (AppGlass): the tint over the blur, a denser one for sheets, the bright edge and the top-left shine.
  Color get glassTint => surface.withValues(alpha: _light ? 0.55 : 0.6);

  /// A glass track on the page itself (segmented control): dense enough that the white selection shows on a white page.
  Color get glassTrack => segment.withValues(alpha: 0.85);

  /// The tab bar: clearer glass, so the list scrolling under it shows through.
  Color get glassClear => surface.withValues(alpha: _light ? 0.32 : 0.4);

  /// The lens over the selected tab.
  Color get glassLens => Colors.white.withValues(alpha: _light ? 0.7 : 0.14);

  /// A brand-tinted glass action, such as the scan button beside the tab bar.
  Color get glassProminent => primary.withValues(alpha: 0.88);

  Color get glassSheet => surface.withValues(alpha: _light ? 0.82 : 0.86);

  Color get glassEdge => Colors.white.withValues(alpha: _light ? 0.75 : 0.16);

  Color get glassShine => Colors.white.withValues(alpha: _light ? 0.5 : 0.1);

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
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
