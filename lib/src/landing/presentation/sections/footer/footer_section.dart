import 'package:coursaty/src/landing/core/breakpoints/responsive.dart';
import 'package:coursaty/src/landing/core/navigation/meddesk_actions.dart';
import 'package:coursaty/src/landing/core/theme/landing_colors.dart';
import 'package:coursaty/src/landing/core/typography/text_role.dart';
import 'package:coursaty/src/landing/data/landing_brand.dart';
import 'package:coursaty/src/landing/presentation/widgets/atoms/brand_logo.dart';
import 'package:coursaty/src/landing/presentation/widgets/layout/anchored_section.dart';
import 'package:coursaty/src/landing/presentation/widgets/organisms/nav_bar.dart';
import 'package:coursaty/src/shared/presentation/widgets/general_widgets/text/custom_text_lib.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

/// Outside pages. One shows up here once its address is set in [LandingBrand].
const _pages = [
  (labelKey: 'footer.link.help', url: LandingBrand.helpUrl),
  (labelKey: 'footer.link.privacy', url: LandingBrand.privacyUrl),
  (labelKey: 'footer.link.terms', url: LandingBrand.termsUrl),
  (labelKey: 'LinkedIn', url: LandingBrand.linkedInUrl),
  (labelKey: 'X', url: LandingBrand.xUrl),
  (labelKey: 'YouTube', url: LandingBrand.youTubeUrl),
];

class FooterSection extends StatelessWidget {
  const FooterSection({super.key});

  @override
  Widget build(BuildContext context) => AnchoredSection(
    sectionId: 'footer',
    background: LandingColors.night,
    verticalPadding: const Responsive(mobile: 48, laptop: 64),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BrandLogo(height: 40, inverse: true),
        const SizedBox(height: 16),
        CustomText(
          'footer.tagline'.tr,
          role: TextRole.bodyLG,
          color: LandingColors.onNight,
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 28,
          runSpacing: 4,
          children: [
            for (final link in landingNavLinks)
              _FooterLink(
                labelKey: link.labelKey,
                onPressed: () => MedDeskActions.scrollTo(link.sectionId),
              ),
            if (MedDeskActions.hasContact)
              const _FooterLink(
                labelKey: 'contact.whatsapp',
                onPressed: MedDeskActions.openContact,
              ),
            for (final page in _pages)
              if (page.url != '#')
                _FooterLink(
                  labelKey: page.labelKey,
                  onPressed: () => launchUrl(
                    Uri.parse(page.url),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
          ],
        ),
        const SizedBox(height: 32),
        CustomText(
          'footer.copyright'.tr.replaceFirst(
            '{year}',
            '${DateTime.now().year}',
          ),
          role: TextRole.bodySM,
          color: LandingColors.onNight,
        ),
      ],
    ),
  );
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.labelKey, required this.onPressed});

  final String labelKey;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: Colors.white,
      visualDensity: VisualDensity.standard,
      padding: const EdgeInsets.symmetric(vertical: 12),
      minimumSize: const Size(44, 44),
    ),
    child: CustomText(labelKey.tr, role: TextRole.bodyMD, color: Colors.white),
  );
}
