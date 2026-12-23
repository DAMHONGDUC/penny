import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart' show BuildContext;
import 'package:system_design/system_design.dart';

import 'app_style.dart';

/// Every dimension in the app, scaled from the 390 × 844 design frame: the kit's steps and measures, then Penny's own.
/// `w*` horizontal, `h*` vertical, `r*` radius, `sp*` font.
final class AppSpacing {
  static double get w2 => SDSpacingConstant.w2;
  static double get w4 => SDSpacingConstant.w4;
  static double get w8 => SDSpacingConstant.w8;
  static double get w12 => SDSpacingConstant.w12;
  static double get w16 => SDSpacingConstant.w16;
  static double get w20 => SDSpacingConstant.w20;
  static double get w24 => SDSpacingConstant.w24;

  static double get h2 => SDSpacingConstant.h2;
  static double get h4 => SDSpacingConstant.h4;
  static double get h8 => SDSpacingConstant.h8;
  static double get h12 => SDSpacingConstant.h12;
  static double get h16 => SDSpacingConstant.h16;
  static double get h20 => SDSpacingConstant.h20;
  static double get h24 => SDSpacingConstant.h24;
  static double get h32 => SDSpacingConstant.h32;
  static double get h48 => SDSpacingConstant.h48;
  static double get h56 => SDSpacingConstant.h56;

  static double get r4 => SDSpacingConstant.r4;
  static double get r12 => SDSpacingConstant.r12;
  static double get r16 => SDSpacingConstant.r16;
  static double get r20 => SDSpacingConstant.r20;
  static double get r24 => SDSpacingConstant.r24;
  static double get r32 => SDSpacingConstant.r32;
  static double get rPill => SDSpacingConstant.r999;

  static double get sp10 => SDSpacingConstant.sp10;
  static double get sp12 => SDSpacingConstant.sp12;
  static double get sp15 => SDSpacingConstant.sp15;
  static double get sp20 => SDSpacingConstant.sp20;
  static double get sp44 => SDSpacingConstant.sp44;

  /// Screen gutter: the one horizontal padding every scroll view applies.
  static double get gutter => SDDimension.gutter;

  /// Between buttons, side by side or stacked (owner's rule).
  static double get actionGap => SDDimension.actionGap;

  /// Gap between stacked cards or sections.
  static double get sectionGap => h20;

  /// Gap between rows of one list.
  static double get listItemGap => h8;

  /// Minimum tap target on both platforms.
  static double get touchTarget => SDDimension.touchTarget;

  /// One pill of a segmented control; with the track's 4 on each side the control is 48 tall.
  static double get segmentHeight => SDDimension.segmentHeight;

  /// Drawn height of a filter chip; its tap area is still [touchTarget].
  static double get chipHeight => SDSpacingConstant.r32;

  /// The pill at the top of every sheet.
  static double get sheetGrabberWidth => SDDimension.sheetGrabberWidth;

  /// Height of one settings / form row.
  static double get rowHeight => SDDimension.rowHeight;

  /// Primary action button height.
  static double get buttonHeight => SDDimension.buttonHeight;

  /// Category circle in the picker.
  static double get categoryCircle => SDSpacingConstant.r48;

  /// A colour choice under the icon grid; big enough to tap (44 pt).
  static double get toneDot => SDSpacingConstant.r44;

  /// Outline of a secondary button.
  static const double stroke = SDDimension.stroke;

  /// Bill thumbnail on the transaction detail screen; a tap opens the full photo.
  static double get billThumb => SDSpacingConstant.r88;

  /// Widest a value may grow at the end of a row before it wraps.
  static double get valueMaxWidth => SDSpacingConstant.w200;

  /// Saved QR shown on the fixed bill screen.
  static double get qrPreview => 112.r;

  /// Height of the bar charts on the statistics screen.
  static double get barChartHeight => 180.h;

  /// Thickness of one bar.
  static double get barWidth => SDSpacingConstant.w6;

  /// Gap between the safe area and anything pinned to the bottom: the nav bar, bottom actions, a sheet's buttons (owner's rule).
  static double get bottomEdge => SDDimension.bottomEdge;

  /// Gap between a sheet's buttons and the keyboard while it is open; the safe area is gone then, so 4 would touch it.
  /// A screen's bottom actions stay behind the keyboard instead (AppBottomActions).
  static double get keyboardGap => SDDimension.keyboardGap;

  /// [bottomEdge], or [keyboardGap] while the keyboard is up.
  static double bottomGap(BuildContext context) => SDDimension.bottomGap(context);

  /// Floating bottom bar: height and side inset; it sits right on the safe area, no extra gap (owner's rule).
  static double get navHeight => SDDimension.navHeight;
  static double get navInset => SDSpacingConstant.w20;

  /// Space a scroll view leaves at its end so the last row sits [h24] above the floating bar.
  /// The home indicator inset is read from the view: the shell's Scaffold zeroes it for its body.
  static double navClearance(BuildContext context) => SDDimension.navClearance(context) + (context.android ? androidNavHeight - navHeight : 0);

  /// Material's navigation bar with labels, its icon buttons, and its add button with that button's corner.
  static const double androidNavHeight = 72;
  static const double androidIconButton = 48;
  static const double androidAddButton = 56;
  static const double androidAddCorner = 16;

  /// The round add button inside the bar.
  static double get navAddButton => SDDimension.navAddButton;

  /// Round icon or avatar at the start of a list row.
  static double get rowIcon => SDDimension.rowIcon;

  /// A payment method's brand tile beside its name (WalletMark).
  static double get walletMark => SDSpacingConstant.r24;

  /// A source's mark beside its value in an info row: a step under [walletMark], so it sits level with the row's text.
  static double get walletMarkRow => SDSpacingConstant.r20;

  /// The same mark beside small text: a caption, a filter chip.
  static double get walletMarkSmall => SDSpacingConstant.r18;

  /// Divider weight: one device pixel on a 2x screen, lighter than any content line.
  static const double hairline = SDDimension.hairline;

  /// Height of a date or time wheel in a sheet.
  static double get wheelPicker => 216.h;

  /// Budget ring on the Home row.
  static double get budgetRing => SDSpacingConstant.r36;

  /// Height of a banner row ("2 payments to confirm").
  static double get bannerHeight => SDSpacingConstant.h52;

  /// Donut chart diameter on the statistics screen.
  static double get donutSize => 200.r;
}
