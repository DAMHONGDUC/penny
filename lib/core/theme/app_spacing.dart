import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart' show BuildContext;
import 'package:system_design_v6/v6.dart';

/// Every dimension in the app, scaled from the 390 × 844 design frame: the kit's steps and measures, then Penny's own.
/// `w*` horizontal, `h*` vertical, `r*` radius, `sp*` font.
final class AppSpacing {
  static double get w2 => SdSpacingConstant.w2;
  static double get w4 => SdSpacingConstant.w4;
  static double get w8 => SdSpacingConstant.w8;
  static double get w12 => SdSpacingConstant.w12;
  static double get w16 => SdSpacingConstant.w16;
  static double get w20 => SdSpacingConstant.w20;
  static double get w24 => SdSpacingConstant.w24;

  static double get h2 => SdSpacingConstant.h2;
  static double get h4 => SdSpacingConstant.h4;
  static double get h8 => SdSpacingConstant.h8;
  static double get h12 => SdSpacingConstant.h12;
  static double get h16 => SdSpacingConstant.h16;
  static double get h20 => SdSpacingConstant.h20;
  static double get h24 => SdSpacingConstant.h24;
  static double get h32 => SdSpacingConstant.h32;
  static double get h48 => SdSpacingConstant.h48;
  static double get h56 => SdSpacingConstant.h56;

  static double get r4 => SdSpacingConstant.r4;
  static double get r12 => SdSpacingConstant.r12;
  static double get r16 => SdSpacingConstant.r16;
  static double get r20 => SdSpacingConstant.r20;
  static double get r24 => SdSpacingConstant.r24;
  static double get r32 => SdSpacingConstant.r32;
  static double get rPill => SdSpacingConstant.r999;

  static double get sp10 => SdSpacingConstant.sp10;
  static double get sp12 => SdSpacingConstant.sp12;
  static double get sp15 => SdSpacingConstant.sp15;
  static double get sp20 => SdSpacingConstant.sp20;
  static double get sp44 => SdSpacingConstant.sp44;

  /// Screen gutter: the one horizontal padding every scroll view applies.
  static double get gutter => SdDimensionV6.gutter;

  /// Between buttons, side by side or stacked (owner's rule).
  static double get actionGap => SdDimensionV6.actionGap;

  /// Gap between stacked cards or sections.
  static double get sectionGap => h20;

  /// Gap between rows of one list.
  static double get listItemGap => h8;

  /// Minimum tap target on both platforms.
  static double get touchTarget => SdDimensionV6.touchTarget;

  /// One pill of a segmented control; with the track's 4 on each side the control is 48 tall.
  static double get segmentHeight => SdDimensionV6.segmentHeight;

  /// Drawn height of a filter chip; its tap area is still [touchTarget].
  static double get chipHeight => SdSpacingConstant.r32;

  /// The pill at the top of every sheet.
  static double get sheetGrabberWidth => SdDimensionV6.sheetGrabberWidth;

  /// Height of one settings / form row.
  static double get rowHeight => SdDimensionV6.rowHeight;

  /// Primary action button height.
  static double get buttonHeight => SdDimensionV6.buttonHeight;

  /// Category circle in the picker.
  static double get categoryCircle => SdSpacingConstant.r48;

  /// A colour choice under the icon grid; big enough to tap (44 pt).
  static double get toneDot => SdSpacingConstant.r44;

  /// Outline of a secondary button.
  static const double stroke = SdDimensionV6.stroke;

  /// Bill thumbnail on the transaction detail screen; a tap opens the full photo.
  static double get billThumb => SdSpacingConstant.r88;

  /// Widest a value may grow at the end of a row before it wraps.
  static double get valueMaxWidth => SdSpacingConstant.w200;

  /// Saved QR shown on the fixed bill screen.
  static double get qrPreview => 112.r;

  /// Height of the bar charts on the statistics screen.
  static double get barChartHeight => 180.h;

  /// Thickness of one bar.
  static double get barWidth => SdSpacingConstant.w6;

  /// Gap between the safe area and anything pinned to the bottom: the nav bar, bottom actions, a sheet's buttons (owner's rule).
  static double get bottomEdge => SdDimensionV6.bottomEdge;

  /// Gap between a sheet's buttons and the keyboard while it is open; the safe area is gone then, so 4 would touch it.
  /// A screen's bottom actions stay behind the keyboard instead (AppBottomActions).
  static double get keyboardGap => SdDimensionV6.keyboardGap;

  /// [bottomEdge], or [keyboardGap] while the keyboard is up.
  static double bottomGap(BuildContext context) => SdDimensionV6.bottomGap(context);

  /// Floating bottom bar: height and side inset; it sits right on the safe area, no extra gap (owner's rule).
  static double get navHeight => SdDimensionV6.navHeight;
  static double get navInset => SdSpacingConstant.w20;

  /// Space a scroll view leaves at its end so the last row sits [h24] above the floating bar.
  /// The home indicator inset is read from the view: the shell's Scaffold zeroes it for its body.
  static double navClearance(BuildContext context) => SdDimensionV6.navClearance(context);

  /// The round add button inside the bar.
  static double get navAddButton => SdDimensionV6.navAddButton;

  /// Round icon or avatar at the start of a list row.
  static double get rowIcon => SdDimensionV6.rowIcon;

  /// A payment method's brand tile beside its name (WalletMark).
  static double get walletMark => SdSpacingConstant.r24;

  /// A source's mark beside its value in an info row: a step under [walletMark], so it sits level with the row's text.
  static double get walletMarkRow => SdSpacingConstant.r20;

  /// The same mark beside small text: a caption, a filter chip.
  static double get walletMarkSmall => SdSpacingConstant.r18;

  /// Divider weight: one device pixel on a 2x screen, lighter than any content line.
  static const double hairline = SdDimensionV6.hairline;

  /// Height of a date or time wheel in a sheet.
  static double get wheelPicker => 216.h;

  /// Budget ring on the Home row.
  static double get budgetRing => SdSpacingConstant.r36;

  /// Height of a banner row ("2 payments to confirm").
  static double get bannerHeight => SdSpacingConstant.h52;

  /// Donut chart diameter on the statistics screen.
  static double get donutSize => 200.r;
}
