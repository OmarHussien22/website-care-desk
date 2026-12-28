import 'package:coursaty/src/landing/core/breakpoints/screen_size.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:coursaty/src/features/site_links/domain/entities/site_links_entity.dart';
import 'package:coursaty/src/features/site_links/presentation/controllers/site_links_controller.dart';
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
];

/// In display order. Their addresses come from the admin dashboard.
const _networks = [
  (name: 'Facebook', key: 'facebook'),
  (name: 'Instagram', key: 'instagram'),
  (name: 'TikTok', key: 'tiktok'),
  (name: 'YouTube', key: 'youtube'),
  (name: 'X', key: 'x'),
  (name: 'LinkedIn', key: 'linkedin'),
];

Future<void> _open(String url) =>
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

class FooterSection extends StatelessWidget {
  const FooterSection({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<SiteLinksController>(
    init: SiteLinksController(),
    builder: (controller) => _build(context, controller.links),
  );

  Widget _build(BuildContext context, SiteLinksEntity links) {
    final wide = ScreenSizeX.of(context).isLaptopOrLarger;
    final brand = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BrandLogo(height: 38, inverse: true),
        const SizedBox(height: 14),
        CustomText(
          'footer.tagline'.tr,
          role: TextRole.bodyLG,
          color: LandingColors.onNight,
        ),
        if (!links.isEmpty) ...[
          const SizedBox(height: 28),
          CustomText(
            'footer.follow'.tr,
            role: TextRole.headingSM,
            color: Colors.white,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final network in _networks)
                if (links.networks[network.key] case final url?)
                  _SocialButton(
                    name: network.name,
                    icon: network.key,
                    onTap: () => _open(url),
                  ),
              if (links.whatsapp.isNotEmpty)
                _SocialButton(
                  name: 'WhatsApp',
                  icon: 'whatsapp',
                  onTap: () => MedDeskActions.openWhatsapp(links.whatsapp),
                ),
            ],
          ),
        ],
      ],
    );
    final sections = _LinkColumn(
      titleKey: 'footer.sections',
      links: [
        for (final link in landingNavLinks)
          _FooterLink(
            labelKey: link.labelKey,
            onPressed: () => MedDeskActions.scrollTo(link.sectionId),
          ),
      ],
    );
    final start = _LinkColumn(
      titleKey: 'footer.start',
      links: [
        const _FooterLink(
          labelKey: 'cta.primary',
          onPressed: MedDeskActions.openRegistration,
        ),
        const _FooterLink(
          labelKey: 'cta.secondary',
          onPressed: MedDeskActions.openClinicLogin,
        ),
        if (links.whatsapp.isNotEmpty)
          _FooterLink(
            labelKey: 'contact.whatsapp',
            onPressed: () => MedDeskActions.openWhatsapp(links.whatsapp),
          ),
        for (final page in _pages)
          if (page.url != '#')
            _FooterLink(
              labelKey: page.labelKey,
              onPressed: () => _open(page.url),
            ),
      ],
    );
    return AnchoredSection(
      sectionId: 'footer',
      background: LandingColors.night,
      verticalPadding: const Responsive(mobile: 48, laptop: 60),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: brand),
                const SizedBox(width: 48),
                Expanded(flex: 3, child: sections),
                const SizedBox(width: 32),
                Expanded(flex: 3, child: start),
              ],
            )
          else ...[
            brand,
            const SizedBox(height: 36),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: sections),
                const SizedBox(width: 20),
                Expanded(child: start),
              ],
            ),
          ],
          const SizedBox(height: 36),
          Divider(color: Colors.white.withValues(alpha: 0.14), height: 1),
          const SizedBox(height: 20),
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
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.name,
    required this.icon,
    required this.onTap,
  });

  final String name;
  final String icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: name,
    child: Material(
      color: Colors.white.withValues(alpha: 0.12),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: SvgPicture.asset(
              'assets/images/social/$icon.svg',
              width: 19,
              height: 19,
              semanticsLabel: name,
            ),
          ),
        ),
      ),
    ),
  );
}

class _LinkColumn extends StatelessWidget {
  const _LinkColumn({required this.titleKey, required this.links});

  final String titleKey;
  final List<Widget> links;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CustomText(titleKey.tr, role: TextRole.headingSM, color: Colors.white),
      const SizedBox(height: 6),
      ...links,
    ],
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
      alignment: AlignmentDirectional.centerStart,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(vertical: 8),
      minimumSize: const Size(44, 40),
    ),
    child: CustomText(
      labelKey.tr,
      role: TextRole.bodyMD,
      color: LandingColors.onNight,
    ),
  );
}
