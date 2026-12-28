import 'package:flutter/widgets.dart';

import '../breakpoints/responsive.dart';
import '../breakpoints/screen_size.dart';
import 'text_role.dart';

/// Font families used by the landing page.
abstract final class _Fonts {
  static const montserrat = 'Montserrat';
}

/// Responsive font-size tables per TextRole (logical px).
const _sizes = {
  TextRole.displayXL: Responsive<double>(
    mobile: 32,
    tablet: 42,
    laptop: 46,
    desktop: 54,
    ultraWide: 62,
  ),
  TextRole.displayLG: Responsive<double>(
    mobile: 26,
    tablet: 32,
    laptop: 34,
    desktop: 40,
    ultraWide: 46,
  ),
  TextRole.headingLG: Responsive<double>(
    mobile: 20,
    tablet: 22,
    laptop: 24,
    desktop: 26,
    ultraWide: 30,
  ),
  TextRole.headingMD: Responsive<double>(
    mobile: 17,
    tablet: 18,
    laptop: 19,
    desktop: 20,
    ultraWide: 22,
  ),
  TextRole.headingSM: Responsive<double>(
    mobile: 15,
    tablet: 16,
    laptop: 16,
    desktop: 17,
    ultraWide: 18,
  ),
  TextRole.bodyLG: Responsive<double>(
    mobile: 15,
    tablet: 16,
    laptop: 16,
    desktop: 17,
    ultraWide: 18,
  ),
  TextRole.bodyMD: Responsive<double>(
    mobile: 14,
    tablet: 14,
    laptop: 15,
    desktop: 15,
    ultraWide: 16,
  ),
  TextRole.bodySM: Responsive<double>(
    mobile: 13,
    tablet: 13,
    laptop: 13,
    desktop: 14,
    ultraWide: 14,
  ),
  TextRole.caption: Responsive<double>(
    mobile: 12,
    tablet: 12,
    laptop: 12,
    desktop: 12,
    ultraWide: 12,
  ),
  TextRole.button: Responsive<double>(
    mobile: 14,
    tablet: 14,
    laptop: 15,
    desktop: 15,
    ultraWide: 15,
  ),
};

const _weights = {
  TextRole.displayXL: FontWeight.w700,
  TextRole.displayLG: FontWeight.w700,
  TextRole.headingLG: FontWeight.w600,
  TextRole.headingMD: FontWeight.w600,
  TextRole.headingSM: FontWeight.w600,
  TextRole.bodyLG: FontWeight.w400,
  TextRole.bodyMD: FontWeight.w400,
  TextRole.bodySM: FontWeight.w400,
  TextRole.caption: FontWeight.w500,
  TextRole.button: FontWeight.w600,
};

const _families = {
  TextRole.displayXL: _Fonts.montserrat,
  TextRole.displayLG: _Fonts.montserrat,
  TextRole.headingLG: _Fonts.montserrat,
  TextRole.headingMD: _Fonts.montserrat,
  TextRole.headingSM: _Fonts.montserrat,
  TextRole.bodyLG: _Fonts.montserrat,
  TextRole.bodyMD: _Fonts.montserrat,
  TextRole.bodySM: _Fonts.montserrat,
  TextRole.caption: _Fonts.montserrat,
  TextRole.button: _Fonts.montserrat,
};

/// Line-height multipliers.
///
/// Arabic letters carry marks above and below the line, so display sizes need
/// more room than Latin ones.
double _lineHeight(TextRole role, bool rtl) {
  if (rtl && (role == TextRole.displayXL || role == TextRole.displayLG)) {
    return 1.28;
  }
  if (rtl && role.name.startsWith('heading')) return 1.4;
  if (rtl && role.name.startsWith('body')) return 1.7;
  if (role == TextRole.displayXL || role == TextRole.displayLG) return 1.1;
  if (role == TextRole.caption) return 1.4;
  if (role.name.startsWith('body') || role == TextRole.button) return 1.5;
  return 1.25; // headings
}

/// Letter spacing in em (approximated as a fraction of font size).
/// Arabic is a joined script: any tracking breaks the joins, so it gets none.
double? _letterSpacing(TextRole role, double fontSize, bool rtl) {
  if (rtl) return 0;
  if (role == TextRole.displayXL || role == TextRole.displayLG) {
    return -0.02 * fontSize;
  }
  if (role.name.startsWith('heading')) return -0.01 * fontSize;
  if (role == TextRole.caption) return 0.02 * fontSize;
  return null; // body / button: 0
}

abstract final class AppTextStyles {
  /// Returns a [TextStyle] for the given [role] resolved for [context]'s breakpoint.
  ///
  /// On laptop+ the size is a fixed logical px value (no screenutil scaling).
  /// On mobile/tablet callers may wrap in screenutil if desired, but the token
  /// already encodes appropriate sizes for those tiers.
  static TextStyle of(BuildContext context, TextRole role, {Color? color}) {
    final size = ScreenSizeX.of(context);
    final fontSize = _sizes[role]!.resolveForSize(size);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return TextStyle(
      fontFamily: rtl ? 'URW' : _families[role],
      fontSize: fontSize,
      fontWeight: _weights[role],
      height: _lineHeight(role, rtl),
      letterSpacing: _letterSpacing(role, fontSize, rtl),
      color: color,
    );
  }
}
