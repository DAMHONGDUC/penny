import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart' show BuildContext, MediaQuery, MediaQueryData, View;

import 'app_icons.dart';

/// Every dimension in the app, scaled from the 390 × 844 design frame.
/// `w*` horizontal, `h*` vertical, `r*` radius, `sp*` font.
final class AppSpacing {
  static double get w2 => 2.w;
  static double get w4 => 4.w;
  static double get w8 => 8.w;
  static double get w12 => 12.w;
  static double get w16 => 16.w;
  static double get w20 => 20.w;
  static double get w24 => 24.w;

  static double get h2 => 2.h;
  static double get h4 => 4.h;
  static double get h8 => 8.h;
  static double get h12 => 12.h;
  static double get h16 => 16.h;
  static double get h20 => 20.h;
  static double get h24 => 24.h;
  static double get h32 => 32.h;
  static double get h48 => 48.h;
  static double get h56 => 56.h;

  static double get r4 => 4.r;
  static double get r12 => 12.r;
  static double get r16 => 16.r;
  static double get r20 => 20.r;
  static double get r24 => 24.r;
  static double get r32 => 32.r;
  static double get rPill => 999.r;

  static double get sp12 => 12.sp;
  static double get sp15 => 15.sp;
  static double get sp20 => 20.sp;
  static double get sp44 => 44.sp;

  /// Screen gutter: the one horizontal padding every scroll view applies.
  static double get gutter => w20;

  /// Between buttons, side by side or stacked (owner's rule).
  static double get actionGap => w20;

  /// Gap between stacked cards or sections.
  static double get sectionGap => h20;

  /// Gap between rows of one list.
  static double get listItemGap => h8;

  /// Minimum tap target on both platforms.
  static double get touchTarget => 44.r;

  /// One pill of a segmented control; with the track's 4 on each side the control is 48 tall.
  static double get segmentHeight => 40.r;

  /// Drawn height of a filter chip; its tap area is still [touchTarget].
  static double get chipHeight => 32.r;

  /// The pill at the top of every sheet.
  static double get sheetGrabberWidth => 36.w;

  /// Height of one settings / form row.
  static double get rowHeight => 52.h;

  /// Primary action button height.
  static double get buttonHeight => 48.h;

  /// Category circle in the picker.
  static double get categoryCircle => 48.r;

  /// A colour choice under the icon grid; big enough to tap (44 pt).
  static double get toneDot => 44.r;

  /// Outline of a secondary button.
  static const double stroke = 1.5;

  /// Bill thumbnail on the transaction detail screen; a tap opens the full photo.
  static double get billThumb => 88.r;

  /// Widest a value may grow at the end of a row before it wraps.
  static double get valueMaxWidth => 200.w;

  /// Saved QR shown on the fixed bill screen.
  static double get qrPreview => 112.r;

  /// Height of the bar charts on the statistics screen.
  static double get barChartHeight => 180.h;

  /// Thickness of one bar.
  static double get barWidth => 6.w;

  /// Gap between the safe area and anything pinned to the bottom: the nav bar, bottom actions, a sheet's buttons (owner's rule).
  static double get bottomEdge => h4;

  /// Gap between a sheet's buttons and the keyboard while it is open; the safe area is gone then, so 4 would touch it.
  /// A screen's bottom actions stay behind the keyboard instead (AppBottomActions).
  static double get keyboardGap => h16;

  /// [bottomEdge], or [keyboardGap] while the keyboard is up.
  static double bottomGap(BuildContext context) => MediaQuery.viewInsetsOf(context).bottom > 0 ? keyboardGap : bottomEdge;

  /// Floating bottom bar: height and side inset; it sits right on the safe area, no extra gap (owner's rule).
  static double get navHeight => 50.h;
  static double get navInset => 20.w;

  /// Space a scroll view leaves at its end so the last row sits [h24] above the floating bar.
  /// The home indicator inset is read from the view: the shell's Scaffold zeroes it for its body.
  static double navClearance(BuildContext context) =>
      MediaQueryData.fromView(View.of(context)).viewPadding.bottom + navHeight + h24;

  /// The round add button inside the bar.
  static double get navAddButton => 44.r;

  /// Round icon or avatar at the start of a list row.
  static double get rowIcon => 40.r;

  /// The Chi / Thu switch on the add screen: two wide halves, easy to hit with a thumb.
  static double get kindSwitch => 240.w;

  /// A payment method's brand tile beside its name (WalletMark).
  static double get walletMark => 24.r;

  /// The same mark beside small text: a caption, a filter chip.
  static double get walletMarkSmall => 18.r;

  /// Divider weight: one device pixel on a 2x screen, lighter than any content line.
  static const double hairline = 0.5;

  /// Divider insets, each the text start of the rows it separates: a plain row, a row led by an
  /// icon (settings links), a row led by a category badge (fixed bills).
  static double get dividerInset => w20;
  static double get dividerIconInset => w16 + AppIconSize.medium.value + w20;
  static double get dividerBadgeInset => w16 + categoryCircle + w12;

  /// Height of a date or time wheel in a sheet.
  static double get wheelPicker => 216.h;

  /// Budget ring on the Home row.
  static double get budgetRing => 36.r;

  /// Height of a banner row ("2 payments to confirm").
  static double get bannerHeight => 52.h;

  /// Donut chart diameter on the statistics screen.
  static double get donutSize => 200.r;
}
