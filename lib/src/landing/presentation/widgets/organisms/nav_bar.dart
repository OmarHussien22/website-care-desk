import '../../../../core/routers/app_routes.dart';
import '../../../core/navigation/meddesk_actions.dart';
import '../../../core/spacing/app_spacing.dart';
import '../../../core/theme/landing_colors.dart';
import '../../controllers/nav_bar_controller.dart';
import '../atoms/app_button.dart';
import '../atoms/brand_logo.dart';
import '../layout/max_content_width.dart';
import 'language_toggle.dart';
import 'nav_link.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

const landingNavLinks = [
  (labelKey: 'nav.journey', sectionId: 'journey'),
  (labelKey: 'nav.product', sectionId: 'product'),
  (labelKey: 'nav.app', sectionId: 'mobile'),
  (labelKey: 'nav.pricing', sectionId: 'pricing'),
  (labelKey: 'nav.faq', sectionId: 'faq'),
];

/// Sits directly on the navy hero, then becomes a white bar once content
/// scrolls under it.
class LandingNavBar extends StatelessWidget {
  const LandingNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<NavBarController>();
    final full = MediaQuery.sizeOf(context).width >= 1180;
    final gap = AppSpacing.sm.resolve(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.page.resolve(context) - gap,
        vertical: gap,
      ),
      child: MaxContentWidth(
        maxWidth: 1440 + gap * 2,
        child: Obx(() {
          final solid = ctrl.scrolledPastThreshold.value;
          final ink = solid ? LandingColors.textPrimary : Colors.white;
          return AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            padding: EdgeInsets.symmetric(
              horizontal: gap,
              vertical: AppSpacing.xs.resolve(context),
            ),
            decoration: BoxDecoration(
              color: solid
                  ? LandingColors.surfaceElevated
                  : LandingColors.surfaceElevated.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                if (solid)
                  BoxShadow(
                    color: LandingColors.night.withValues(alpha: 0.16),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
              ],
            ),
            child: Row(
              children: [
                Flexible(
                  flex: full ? 0 : 1,
                  child: Semantics(
                    button: true,
                    child: InkWell(
                      onTap: () => ctrl.navigateTo('hero'),
                      borderRadius: BorderRadius.circular(8),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: BrandLogo(height: 34, inverse: !solid),
                      ),
                    ),
                  ),
                ),
                if (full) ...[
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        children: [
                          for (final link in landingNavLinks)
                            NavLink(
                              labelKey: link.labelKey,
                              sectionId: link.sectionId,
                              textColor: solid ? null : Colors.white,
                            ),
                        ],
                      ),
                    ),
                  ),
                  LanguageToggle(onSurface: solid),
                  AppButton(
                    label: 'nav.login'.tr,
                    onPressed: MedDeskActions.openClinicLogin,
                    variant: solid
                        ? AppButtonVariant.ghost
                        : AppButtonVariant.inverseGhost,
                  ),
                  const SizedBox(width: 8),
                  AppButton(
                    label: 'nav.cta.demo'.tr,
                    onPressed: MedDeskActions.openRegistration,
                    variant: solid
                        ? AppButtonVariant.primary
                        : AppButtonVariant.inverse,
                  ),
                ] else ...[
                  const Spacer(),
                  LanguageToggle(onSurface: solid),
                  IconButton(
                    tooltip: 'nav.menu.open'.tr,
                    onPressed: () async {
                      ctrl.openDrawer();
                      await Get.toNamed<void>(AppRoutes.landingMenu);
                      ctrl.closeDrawer();
                    },
                    icon: Icon(Icons.menu_rounded, color: ink),
                  ),
                ],
              ],
            ),
          );
        }),
      ),
    );
  }
}
