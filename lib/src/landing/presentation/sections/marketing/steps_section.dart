import 'package:coursaty/src/landing/core/breakpoints/screen_size.dart';
import 'package:coursaty/src/landing/core/navigation/meddesk_actions.dart';
import 'package:coursaty/src/landing/core/theme/landing_colors.dart';
import 'package:coursaty/src/landing/core/typography/text_role.dart';
import 'package:coursaty/src/landing/presentation/sections/marketing/marketing_sections.dart';
import 'package:coursaty/src/landing/presentation/widgets/atoms/app_button.dart';
import 'package:coursaty/src/landing/presentation/widgets/layout/anchored_section.dart';
import 'package:coursaty/src/shared/presentation/widgets/general_widgets/text/custom_text_lib.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// From signing up to the first patient, as four stops on one line. The line
/// draws itself once, when the panel comes into view.
class HowItWorksSection extends StatefulWidget {
  const HowItWorksSection({super.key});

  @override
  State<HowItWorksSection> createState() => _HowItWorksSectionState();
}

class _HowItWorksSectionState extends State<HowItWorksSection> {
  static const _steps = [
    (key: 'register', icon: Icons.add_business_outlined),
    (key: 'center', icon: Icons.tune_rounded),
    (key: 'doctors', icon: Icons.group_add_outlined),
    (key: 'appointments', icon: Icons.event_available_outlined),
  ];

  bool _seen = false;

  @override
  Widget build(BuildContext context) {
    final size = ScreenSizeX.of(context);
    final wide = size.isLaptopOrLarger;
    final still = MediaQuery.disableAnimationsOf(context);
    final button = AppButton(
      label: 'cta.primary'.tr,
      onPressed: MedDeskActions.openRegistration,
      variant: AppButtonVariant.inverse,
    );
    const title = SectionTitle('how.title', color: Colors.white);
    return AnchoredSection(
      sectionId: 'how-it-works',
      background: LandingColors.surfaceElevated,
      child: VisibilityDetector(
        key: const Key('steps'),
        onVisibilityChanged: (info) {
          if (!_seen && mounted && info.visibleFraction > 0.35) {
            setState(() => _seen = true);
          }
        },
        child: Container(
          padding: EdgeInsets.all(wide ? 52 : 24),
          decoration: BoxDecoration(
            color: LandingColors.accent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: _seen || still ? 1 : 0),
            duration: still
                ? Duration.zero
                : const Duration(milliseconds: 1500),
            curve: Curves.easeOutCubic,
            builder: (context, drawn, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (size.isMobile)
                  title
                else
                  Row(
                    children: [
                      const Expanded(child: title),
                      const SizedBox(width: 24),
                      button,
                    ],
                  ),
                SizedBox(height: wide ? 48 : 32),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (index, step) in _steps.indexed)
                        Expanded(
                          child: _Step(
                            index: index,
                            stepKey: step.key,
                            icon: step.icon,
                            last: index == _steps.length - 1,
                            reached: drawn * _steps.length - index,
                            across: true,
                          ),
                        ),
                    ],
                  )
                else
                  for (final (index, step) in _steps.indexed)
                    _Step(
                      index: index,
                      stepKey: step.key,
                      icon: step.icon,
                      last: index == _steps.length - 1,
                      reached: drawn * _steps.length - index,
                      across: false,
                    ),
                if (size.isMobile) ...[const SizedBox(height: 28), button],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.index,
    required this.stepKey,
    required this.icon,
    required this.last,
    required this.reached,
    required this.across,
  });

  final int index;
  final String stepKey;
  final IconData icon;
  final bool last;

  /// 0 when the line arrives at this stop, 1 when it arrives at the next.
  final double reached;
  final bool across;

  static const double _stop = 52;

  @override
  Widget build(BuildContext context) {
    final lit = (reached * 3).clamp(0.0, 1.0);
    final filled = reached.clamp(0.0, 1.0);
    final stop = Container(
      width: _stop,
      height: _stop,
      decoration: BoxDecoration(
        color: Color.lerp(LandingColors.accent, Colors.white, lit),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white54, width: 1.5),
      ),
      child: Icon(
        icon,
        size: 24,
        color: Color.lerp(Colors.white, LandingColors.accent, lit),
      ),
    );
    Widget line() => DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: across
              ? AlignmentDirectional.centerStart
              : AlignmentDirectional.topCenter,
          end: across
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.bottomCenter,
          colors: const [Colors.white, Colors.white24],
          stops: [filled, filled],
        ),
      ),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          '${index + 1}. ${'how.$stepKey.title'.tr}',
          role: TextRole.headingMD,
          color: Colors.white,
        ),
        const SizedBox(height: 6),
        CustomText(
          'how.$stepKey.desc'.tr,
          role: TextRole.bodyLG,
          color: LandingColors.onNight,
        ),
      ],
    );
    if (across) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              stop,
              Expanded(
                child: last
                    ? const SizedBox(height: 2)
                    : SizedBox(height: 2, child: line()),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 28),
            child: text,
          ),
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              stop,
              if (!last) Expanded(child: SizedBox(width: 2, child: line())),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 10, bottom: last ? 0 : 28),
              child: text,
            ),
          ),
        ],
      ),
    );
  }
}
