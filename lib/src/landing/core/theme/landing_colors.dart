import 'package:coursaty/src/core/styles/colors/app_colors.dart';
import 'package:coursaty/src/core/app/meddesk_config.dart';
import 'package:flutter/material.dart';

/// Convenience accessors for landing-specific color tokens.
/// Always reads from the currently active theme (light / dark).
abstract final class LandingColors {
  static Color get surfaceMuted => AppColors.get.surfaceMuted;
  static Color get surfaceElevated => AppColors.get.surfaceElevated;
  static Color get borderSubtle => AppColors.get.borderSubtle;
  static Color get accentGradientStart => AppColors.get.accentGradientStart;
  static Color get accentGradientEnd => AppColors.get.accentGradientEnd;
  static Color get textPrimary => AppColors.get.textPrimary;
  static Color get textSecondary => AppColors.get.textSecondary;
  static Color get textInverse => AppColors.get.textInverse;
  static Color get onBrand => AppColors.get.white;
  static Color get heroHighlight => AppColors.get.heroHighlight;

  static LinearGradient get accentGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentGradientStart, accentGradientEnd],
  );

  /// Solid CTA fill — brand primary (deep teal). Contrasts on gradient & white.
  static const Color accent = MedDeskConfig.primaryColor;

  /// CTA hover — darker primary.
  static const Color accentHover = MedDeskConfig.primaryHoverColor;

  /// Brand secondary — muted slate-teal for secondary accents & decorative tints.
  static const Color secondary = MedDeskConfig.secondaryColor;

  /// Emerald green for positive indicators and emphasized headline text.
  static Color get success => AppColors.get.success;

  /// Deepest brand field, used at the bottom of the hero and in the footer.
  static const Color night = Color(0xFF082231);

  /// Secondary text on navy fields.
  static const Color onNight = Color(0xFFBFD3DC);
}

/// The five appointment states of the product, in the order a visit goes
/// through them. [hue] is the bright marker colour of the dashboard, [deep] is
/// dark enough to carry white text on a full-width field.
enum VisitStage {
  booked(Color(0xFF8A5CF0), Color(0xFF43268F)),
  confirmed(Color(0xFF4A86F7), Color(0xFF1A479E)),
  waiting(Color(0xFFE79D12), Color(0xFF7D4A00)),
  withDoctor(Color(0xFF23A9C6), Color(0xFF075A70)),
  done(Color(0xFF25AC69), Color(0xFF0B6640));

  const VisitStage(this.hue, this.deep);

  final Color hue;
  final Color deep;

  String get stateKey => 'stage.$name.state';
  String get titleKey => 'stage.$name.title';
  String get descKey => 'stage.$name.desc';
}
