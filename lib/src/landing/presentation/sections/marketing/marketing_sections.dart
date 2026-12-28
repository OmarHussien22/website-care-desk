import 'package:coursaty/src/features/site_links/presentation/controllers/site_links_controller.dart';
import 'package:coursaty/src/landing/core/navigation/meddesk_actions.dart';
import 'package:coursaty/src/landing/core/spacing/app_spacing.dart';
import 'package:coursaty/src/landing/presentation/widgets/atoms/app_button.dart';
import 'package:coursaty/src/landing/presentation/widgets/molecules/screen_shot.dart';
import 'package:coursaty/src/landing/core/breakpoints/screen_size.dart';
import 'package:coursaty/src/landing/core/theme/landing_colors.dart';
import 'package:coursaty/src/landing/core/typography/text_role.dart';
import 'package:coursaty/src/landing/presentation/widgets/layout/anchored_section.dart';
import 'package:coursaty/src/shared/presentation/widgets/general_widgets/text/custom_text_lib.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FaqSection extends StatelessWidget {
  const FaqSection({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = ScreenSizeX.of(context).isLaptopOrLarger;
    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle('faq.title'),
        GetBuilder<SiteLinksController>(
          init: SiteLinksController(),
          builder: (controller) => controller.links.whatsapp.isEmpty
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: AppButton(
                    label: 'contact.whatsapp'.tr,
                    onPressed: () =>
                        MedDeskActions.openWhatsapp(controller.links.whatsapp),
                    variant: AppButtonVariant.secondary,
                  ),
                ),
        ),
      ],
    );
    final questions = Column(
      children: [
        for (int index = 1; index <= 6; index++)
          _FaqTile(questionKey: 'faq.q$index', answerKey: 'faq.a$index'),
      ],
    );
    return AnchoredSection(
      sectionId: 'faq',
      background: LandingColors.surfaceElevated,
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 4, child: intro),
                const SizedBox(width: 72),
                Expanded(flex: 7, child: questions),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [intro, const SizedBox(height: 24), questions],
            ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.questionKey, required this.answerKey});

  final String questionKey;
  final String answerKey;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: ExpansionTile(
      shape: Border(bottom: BorderSide(color: LandingColors.borderSubtle)),
      collapsedShape: Border(
        bottom: BorderSide(color: LandingColors.borderSubtle),
      ),
      iconColor: LandingColors.accent,
      collapsedIconColor: LandingColors.secondary,
      tilePadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      childrenPadding: const EdgeInsets.fromLTRB(4, 0, 4, 22),
      expandedAlignment: AlignmentDirectional.centerStart.resolve(
        Directionality.of(context),
      ),
      title: CustomText(
        questionKey.tr,
        role: TextRole.headingSM,
        color: LandingColors.textPrimary,
      ),
      children: [
        CustomText(
          answerKey.tr,
          role: TextRole.bodyLG,
          color: LandingColors.textSecondary,
        ),
      ],
    ),
  );
}

class FinalCtaSection extends StatelessWidget {
  const FinalCtaSection({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const StageStrip(),
      AnchoredSection(
        sectionId: 'cta',
        background: LandingColors.accent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: CustomText(
                'cta.title'.tr,
                role: TextRole.displayXL,
                color: Colors.white,
              ),
            ),
            SizedBox(height: AppSpacing.md.resolve(context)),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: CustomText(
                'cta.subtitle'.tr,
                role: TextRole.bodyLG,
                color: LandingColors.onNight,
              ),
            ),
            SizedBox(height: AppSpacing.lg.resolve(context)),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                AppButton(
                  label: 'cta.primary'.tr,
                  onPressed: MedDeskActions.openRegistration,
                  variant: AppButtonVariant.inverse,
                ),
                AppButton(
                  label: 'cta.secondary'.tr,
                  onPressed: MedDeskActions.openClinicLogin,
                  variant: AppButtonVariant.inverseOutline,
                ),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}

/// Section heading at the reading edge.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.titleKey, {super.key, this.color});

  final String titleKey;
  final Color? color;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 1080),
    child: Semantics(
      header: true,
      child: CustomText(
        titleKey.tr,
        role: TextRole.displayLG,
        color: color ?? LandingColors.textPrimary,
      ),
    ),
  );
}
