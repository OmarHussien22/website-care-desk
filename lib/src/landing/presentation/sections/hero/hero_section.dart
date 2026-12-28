import 'package:coursaty/src/landing/core/breakpoints/screen_size.dart';
import 'package:coursaty/src/landing/core/scrolling/landing_scroll_controller.dart';
import 'package:coursaty/src/landing/core/spacing/app_spacing.dart';
import 'package:coursaty/src/landing/core/theme/landing_colors.dart';
import 'package:coursaty/src/landing/core/typography/text_role.dart';
import 'package:coursaty/src/landing/presentation/sections/hero/widgets/hero_cta_row.dart';
import 'package:coursaty/src/landing/presentation/widgets/layout/max_content_width.dart';
import 'package:coursaty/src/landing/presentation/widgets/molecules/screen_shot.dart';
import 'package:coursaty/src/shared/presentation/widgets/general_widgets/text/custom_text_lib.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Navy opening field: the promise, the two actions, then the real dashboard
/// and the real patient app rising out of the bottom edge.
class HeroSection extends StatefulWidget {
  const HeroSection({super.key});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> {
  final GlobalKey _key = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Get.find<LandingScrollController>().registerSection('hero', _key);
      }
    });
  }

  @override
  void dispose() {
    if (Get.isRegistered<LandingScrollController>()) {
      Get.find<LandingScrollController>().unregisterSection('hero');
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = ScreenSizeX.of(context);
    final page = AppSpacing.page.resolve(context);
    return Container(
      key: _key,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [LandingColors.accent, LandingColors.night],
        ),
      ),
      child: Column(
        children: [
          SizedBox(height: size.isLaptopOrLarger ? 124 : 104),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: page),
            child: const MaxContentWidth(child: _Promise()),
          ),
          SizedBox(height: AppSpacing.lg.resolve(context) + 8),
          if (size.isMobile)
            const _MobileStage()
          else
            Padding(
              padding: EdgeInsets.symmetric(horizontal: page),
              child: const MaxContentWidth(
                maxWidth: 1320,
                child: _DesktopStage(),
              ),
            ),
          const StageStrip(),
        ],
      ),
    );
  }
}

class _Promise extends StatelessWidget {
  const _Promise();

  @override
  Widget build(BuildContext context) {
    final headline = Semantics(
      header: true,
      child: CustomText(
        'hero.headline'.tr,
        role: TextRole.displayXL,
        color: Colors.white,
      ),
    );
    final supporting = CustomText(
      'hero.subheadline'.tr,
      role: TextRole.bodyLG,
      color: LandingColors.onNight,
    );
    if (!ScreenSizeX.of(context).isLaptopOrLarger) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          headline,
          const SizedBox(height: 18),
          supporting,
          const SizedBox(height: 28),
          const HeroCtaRow(),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          // One line in Arabic, two even ones in English.
          constraints: BoxConstraints(
            maxWidth: Directionality.of(context) == TextDirection.rtl
                ? 1240
                : 940,
          ),
          child: headline,
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 7,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: supporting,
                ),
              ),
            ),
            const SizedBox(width: 32),
            const Expanded(
              flex: 4,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: HeroCtaRow(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The dashboard lies back at first and stands up as the page scrolls.
class _DesktopStage extends StatelessWidget {
  const _DesktopStage();

  @override
  Widget build(BuildContext context) {
    final scroll = Get.find<LandingScrollController>().scrollController;
    final still = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final phone = width * 0.19;
        final height = width / (1440 / 900) * 0.92;
        final scene = Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: AnimatedBuilder(
                animation: scroll,
                child: const ScreenSheet(
                  radius: 18,
                  child: ScreenShot(
                    'home',
                    labelKey: 'shot.home',
                    firstScreen: true,
                  ),
                ),
                builder: (context, child) {
                  final offset = scroll.hasClients ? scroll.offset : 0.0;
                  final lying = still
                      ? 0.0
                      : 1 - (offset / 460).clamp(0.0, 1.0);
                  return Transform(
                    alignment: Alignment.topCenter,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0007)
                      ..rotateX(-0.42 * lying),
                    child: child,
                  );
                },
              ),
            ),
            PositionedDirectional(
              end: -width * 0.012,
              top: height - PhoneFrame.heightFor(phone) * 0.86,
              child: PhoneFrame(
                'app_home',
                labelKey: 'shot.app_home',
                width: phone,
                firstScreen: true,
              ),
            ),
          ],
        );
        return ClipRect(
          clipper: const _FloorClipper(),
          child: SizedBox(height: height, width: width, child: scene),
        );
      },
    );
  }
}

/// Cuts the scene at the bottom edge only, so shadows keep their sides.
class _FloorClipper extends CustomClipper<Rect> {
  const _FloorClipper();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-400, -400, size.width + 400, size.height);

  @override
  bool shouldReclip(_FloorClipper oldClipper) => false;
}

class _MobileStage extends StatelessWidget {
  const _MobileStage();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final sheet = width * 1.75;
    final phone = width * 0.44;
    return ClipRect(
      child: SizedBox(
        width: width,
        height: PhoneFrame.heightFor(phone) * 0.92,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            PositionedDirectional(
              start: 20,
              top: 36,
              width: sheet,
              child: const ScreenSheet(
                child: ScreenShot.content(
                  'home',
                  labelKey: 'shot.home',
                  // Its title sits higher than on the other pages.
                  crop: Size(0.807, 0.928),
                ),
              ),
            ),
            PositionedDirectional(
              end: 20,
              top: 0,
              child: PhoneFrame(
                'app_home',
                labelKey: 'shot.app_home',
                width: phone,
                firstScreen: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
