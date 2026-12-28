import 'package:coursaty/src/landing/core/breakpoints/screen_size.dart';
import 'package:coursaty/src/landing/core/theme/landing_colors.dart';
import 'package:coursaty/src/landing/core/typography/text_role.dart';
import 'package:coursaty/src/landing/presentation/sections/marketing/marketing_sections.dart';
import 'package:coursaty/src/landing/presentation/widgets/layout/anchored_section.dart';
import 'package:coursaty/src/landing/presentation/widgets/molecules/screen_shot.dart';
import 'package:coursaty/src/shared/presentation/widgets/general_widgets/text/custom_text_lib.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Who works in it: each role next to the screen that role lives in, tinted
/// with the visit state it is responsible for.
class TeamSection extends StatelessWidget {
  const TeamSection({super.key});

  static const _trust = [
    (icon: Icons.admin_panel_settings_outlined, key: 'trust.access'),
    (icon: Icons.lock_outline_rounded, key: 'trust.isolation'),
    (icon: Icons.translate_rounded, key: 'trust.language'),
  ];

  @override
  Widget build(BuildContext context) {
    final size = ScreenSizeX.of(context);
    const reception = _RolePanel(
      role: 'reception',
      shot: 'queue',
      labelKey: 'shot.queue',
      stage: VisitStage.waiting,
      field: Color(0xFFFCEFD6),
    );
    const doctors = _RolePanel(
      role: 'doctors',
      shot: 'visits',
      labelKey: 'shot.visits',
      stage: VisitStage.withDoctor,
      field: Color(0xFFD9EFF4),
    );
    return AnchoredSection(
      sectionId: 'audiences',
      background: LandingColors.surfaceMuted,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle('audiences.title'),
          SizedBox(height: size.isLaptopOrLarger ? 36 : 24),
          if (size.isMobile) ...[
            reception,
            const SizedBox(height: 16),
            doctors,
          ] else
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: reception),
                SizedBox(width: 20),
                Expanded(child: doctors),
              ],
            ),
          SizedBox(height: size.isMobile ? 16 : 20),
          _RolePanel(
            role: 'centers',
            shot: 'reports',
            labelKey: 'product.reports.title',
            stage: VisitStage.done,
            field: const Color(0xFFDCF1E5),
            beside: size.isLaptopOrLarger,
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 36,
            runSpacing: 14,
            children: [
              for (final item in _trust)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(item.icon, size: 20, color: LandingColors.accent),
                    const SizedBox(width: 10),
                    Flexible(
                      child: CustomText(
                        item.key.tr,
                        role: TextRole.bodyLG,
                        color: LandingColors.textPrimary,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RolePanel extends StatelessWidget {
  const _RolePanel({
    required this.role,
    required this.shot,
    required this.labelKey,
    required this.stage,
    required this.field,
    this.beside = false,
  });

  final String role;
  final String shot;
  final String labelKey;
  final VisitStage stage;
  final Color field;

  /// Text and screen share a row instead of stacking.
  final bool beside;

  @override
  Widget build(BuildContext context) {
    final mobile = ScreenSizeX.of(context).isMobile;
    final gap = mobile ? 22.0 : 32.0;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          'audiences.$role.title'.tr,
          role: TextRole.headingLG,
          color: stage.deep,
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 460,
            // Keeps the screens of neighbouring panels on one line.
            minHeight: beside || mobile ? 0 : 56,
          ),
          child: CustomText(
            'audiences.$role.desc'.tr,
            role: TextRole.bodyLG,
            color: LandingColors.textPrimary,
          ),
        ),
      ],
    );
    // The screen runs off the end and bottom edges of its panel.
    final screen = SizedBox(
      height: mobile ? 220 : 290,
      child: LayoutBuilder(
        builder: (context, box) => ClipRect(
          child: OverflowBox(
            alignment: AlignmentDirectional.topStart,
            minWidth: box.maxWidth * (mobile ? 1.7 : 1.12),
            maxWidth: box.maxWidth * (mobile ? 1.7 : 1.12),
            maxHeight: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ScreenShot.content(shot, labelKey: labelKey),
            ),
          ),
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: field,
        child: beside
            ? Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Padding(padding: EdgeInsets.all(gap), child: text),
                  ),
                  Expanded(
                    flex: 7,
                    child: Padding(
                      padding: EdgeInsets.only(top: gap),
                      child: screen,
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(gap, gap, gap, 24),
                    child: text,
                  ),
                  Padding(
                    padding: EdgeInsetsDirectional.only(start: gap),
                    child: screen,
                  ),
                ],
              ),
      ),
    );
  }
}
