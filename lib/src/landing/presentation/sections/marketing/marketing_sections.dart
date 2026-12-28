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

/// Who works in it, and what keeps each of them to their own part.
class TeamSection extends StatelessWidget {
  const TeamSection({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = ScreenSizeX.of(context).isLaptopOrLarger;
    return AnchoredSection(
      sectionId: 'audiences',
      background: LandingColors.surfaceMuted,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Title('audiences.title'),
          SizedBox(height: wide ? 56 : 32),
          _Columns(
            children: [
              for (final role in const ['reception', 'doctors', 'centers'])
                _TextBlock(
                  titleKey: 'audiences.$role.title',
                  descKey: 'audiences.$role.desc',
                  role: TextRole.headingLG,
                ),
            ],
          ),
          SizedBox(height: wide ? 64 : 40),
          Divider(color: LandingColors.borderSubtle, height: 1),
          SizedBox(height: wide ? 28 : 24),
          Wrap(
            spacing: 36,
            runSpacing: 12,
            children: [
              for (final key in const [
                'trust.access',
                'trust.isolation',
                'trust.language',
              ])
                CustomText(
                  key.tr,
                  role: TextRole.bodyMD,
                  color: LandingColors.textSecondary,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class HowItWorksSection extends StatelessWidget {
  const HowItWorksSection({super.key});

  static const _steps = ['register', 'center', 'doctors', 'appointments'];

  @override
  Widget build(BuildContext context) {
    final wide = ScreenSizeX.of(context).isLaptopOrLarger;
    return AnchoredSection(
      sectionId: 'how-it-works',
      background: LandingColors.surfaceElevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Title('how.title'),
          SizedBox(height: wide ? 48 : 28),
          for (final (index, step) in _steps.indexed)
            Container(
              padding: EdgeInsets.symmetric(vertical: wide ? 24 : 20),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: LandingColors.borderSubtle),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: wide ? 96 : 44,
                    child: CustomText(
                      '${index + 1}',
                      role: TextRole.headingLG,
                      color: LandingColors.accentGradientEnd,
                    ),
                  ),
                  Expanded(
                    child: Flex(
                      direction: wide ? Axis.horizontal : Axis.vertical,
                      crossAxisAlignment: wide
                          ? CrossAxisAlignment.center
                          : CrossAxisAlignment.stretch,
                      mainAxisSize: wide ? MainAxisSize.max : MainAxisSize.min,
                      children: [
                        _maybeExpanded(
                          wide,
                          CustomText(
                            'how.$step.title'.tr,
                            role: TextRole.headingMD,
                            color: LandingColors.textPrimary,
                          ),
                        ),
                        SizedBox(width: wide ? 40 : 0, height: wide ? 0 : 6),
                        _maybeExpanded(
                          wide,
                          CustomText(
                            'how.$step.desc'.tr,
                            role: TextRole.bodyLG,
                            color: LandingColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static Widget _maybeExpanded(bool wide, Widget child) =>
      wide ? Expanded(child: child) : child;
}

class FaqSection extends StatelessWidget {
  const FaqSection({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = ScreenSizeX.of(context).isLaptopOrLarger;
    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Title('faq.title'),
        if (MedDeskActions.hasContact) ...[
          const SizedBox(height: 24),
          AppButton(
            label: 'contact.whatsapp'.tr,
            onPressed: MedDeskActions.openContact,
            variant: AppButtonVariant.secondary,
          ),
        ],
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

class _Title extends StatelessWidget {
  const _Title(this.titleKey);

  final String titleKey;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 1080),
    child: Semantics(
      header: true,
      child: CustomText(
        titleKey.tr,
        role: TextRole.displayLG,
        color: LandingColors.textPrimary,
      ),
    ),
  );
}

/// Text columns separated by rules; one below the other on small screens.
class _Columns extends StatelessWidget {
  const _Columns({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (!ScreenSizeX.of(context).isLaptopOrLarger) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) const SizedBox(height: 28),
            child,
          ],
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0)
              VerticalDivider(color: LandingColors.borderSubtle, width: 72),
            Expanded(child: child),
          ],
        ],
      ),
    );
  }
}

class _TextBlock extends StatelessWidget {
  const _TextBlock({
    required this.titleKey,
    required this.descKey,
    required this.role,
  });

  final String titleKey;
  final String descKey;
  final TextRole role;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CustomText(titleKey.tr, role: role, color: LandingColors.textPrimary),
      const SizedBox(height: 12),
      CustomText(
        descKey.tr,
        role: TextRole.bodyLG,
        color: LandingColors.textSecondary,
      ),
    ],
  );
}
