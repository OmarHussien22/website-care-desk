import 'package:coursaty/src/core/network_structure/resources/data_state/data_state.dart';
import 'package:coursaty/src/features/clinic_onboarding/domain/entities/plan_entity.dart';
import 'package:coursaty/src/features/clinic_onboarding/presentation/controllers/pricing_controller.dart';
import 'package:coursaty/src/landing/core/breakpoints/screen_size.dart';
import 'package:coursaty/src/landing/core/navigation/meddesk_actions.dart';
import 'package:coursaty/src/landing/core/theme/landing_colors.dart';
import 'package:coursaty/src/landing/core/typography/app_text_styles.dart';
import 'package:coursaty/src/landing/core/typography/text_role.dart';
import 'package:coursaty/src/landing/presentation/widgets/atoms/app_button.dart';
import 'package:coursaty/src/landing/presentation/widgets/layout/anchored_section.dart';
import 'package:coursaty/src/landing/presentation/widgets/molecules/section_header.dart';
import 'package:coursaty/src/shared/presentation/widgets/general_widgets/text/custom_text_lib.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PricingSection extends StatelessWidget {
  const PricingSection({super.key});

  @override
  Widget build(BuildContext context) => AnchoredSection(
    sectionId: 'pricing',
    background: LandingColors.surfaceMuted,
    child: Column(
      children: [
        const SectionHeader(
          titleKey: 'pricing.title',
          subtitleKey: 'pricing.subtitle',
          alignStart: true,
        ),
        const SizedBox(height: 32.0),
        GetBuilder<PricingController>(
          init: PricingController(),
          builder: (controller) {
            if (!controller.endpointAvailable) {
              return const _CatalogState(
                icon: Icons.cloud_off_rounded,
                messageKey: 'pricing.unavailable',
              );
            }
            if (controller.isLoading) return const _LoadingState();
            if (controller.state is DataFailed<List<PlanEntity>>) {
              return _CatalogState(
                icon: Icons.cloud_sync_rounded,
                messageKey: 'pricing.load_error',
                onRetry: controller.fetchPlans,
              );
            }
            final plans = controller.state.data ?? const <PlanEntity>[];
            if (plans.isEmpty) {
              return const _CatalogState(
                icon: Icons.layers_clear_rounded,
                messageKey: 'pricing.empty',
              );
            }
            return _Plans(plans: plans);
          },
        ),
      ],
    ),
  );
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(99.0),
        child: SizedBox(
          width: 180.0,
          child: LinearProgressIndicator(
            minHeight: 4.0,
            color: LandingColors.accent,
            backgroundColor: LandingColors.surfaceMuted,
          ),
        ),
      ),
      const SizedBox(height: 14.0),
      CustomText(
        'pricing.loading'.tr,
        role: TextRole.bodyMD,
        color: LandingColors.textSecondary,
      ),
    ],
  );
}

class _CatalogState extends StatelessWidget {
  const _CatalogState({
    required this.icon,
    required this.messageKey,
    this.onRetry,
  });

  final IconData icon;
  final String messageKey;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    constraints: const BoxConstraints(maxWidth: 720.0),
    padding: const EdgeInsets.all(30.0),
    decoration: BoxDecoration(
      color: LandingColors.surfaceMuted,
      borderRadius: BorderRadius.circular(16.0),
      border: Border.all(color: LandingColors.borderSubtle),
    ),
    child: Column(
      children: [
        Container(
          width: 52.0,
          height: 52.0,
          decoration: BoxDecoration(
            color: LandingColors.accent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(15.0),
          ),
          child: Icon(icon, color: LandingColors.accent, size: 27.0),
        ),
        const SizedBox(height: 16.0),
        CustomText(
          messageKey.tr,
          role: TextRole.bodyMD,
          color: LandingColors.textSecondary,
          textAlign: TextAlign.center,
        ),
        if (onRetry != null) ...[
          const SizedBox(height: 18.0),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18.0),
            label: CustomText(
              'pricing.retry'.tr,
              role: TextRole.button,
              color: Colors.white,
              fontWeight: FW.bold,
            ),
            style: FilledButton.styleFrom(
              visualDensity: VisualDensity.standard,
              minimumSize: const Size(48.0, 48.0),
              backgroundColor: LandingColors.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 14.0,
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

String _money(double value) => value.toStringAsFixed(value % 1 == 0 ? 0 : 2);

String _currency(String code) =>
    code == 'EGP' && Get.locale?.languageCode == 'ar' ? 'ج.م' : code;

double _perMonth(PlanEntity plan) =>
    plan.durationDays <= 0 ? 0 : plan.finalPrice / plan.durationDays * 30;

/// The free trial as its own offer, then the paid plans side by side.
class _Plans extends StatelessWidget {
  const _Plans({required this.plans});

  final List<PlanEntity> plans;

  @override
  Widget build(BuildContext context) {
    final trial = plans.firstWhereOrNull(
      (plan) => plan.type == 'trial' && plan.finalPrice == 0,
    );
    final paid = [
      for (final plan in plans)
        if (plan != trial) plan,
    ];
    // Every card lists the same features in the same order, so the plans can
    // be compared line by line.
    final features = <String, PlanFeatureEntity>{
      for (final plan in plans)
        for (final feature in plan.features) feature.key: feature,
    }.values.toList();

    final priced = paid.where((plan) => _perMonth(plan) > 0).toList()
      ..sort((a, b) => _perMonth(a).compareTo(_perMonth(b)));
    final best =
        priced.length > 1 && _perMonth(priced[0]) < _perMonth(priced[1])
        ? priced.first
        : null;

    final size = ScreenSizeX.of(context);
    final columns = size.isMobile
        ? 1
        : size.isTablet
        ? 2
        : paid.length == 4 && !size.isLaptop
        ? 4
        : 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (trial != null) _TrialOffer(plan: trial),
        if (columns == 1)
          for (final plan in paid) ...[
            const SizedBox(height: 20.0),
            PricingCard(plan: plan, best: plan == best, features: features),
          ]
        else
          for (int start = 0; start < paid.length; start += columns) ...[
            const SizedBox(height: 24.0),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int slot = 0; slot < columns; slot++) ...[
                    if (slot > 0) const SizedBox(width: 20.0),
                    Expanded(
                      child: start + slot < paid.length
                          ? PricingCard(
                              plan: paid[start + slot],
                              best: paid[start + slot] == best,
                              features: features,
                              aligned: true,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ],
      ],
    );
  }
}

class _TrialOffer extends StatelessWidget {
  const _TrialOffer({required this.plan});

  final PlanEntity plan;

  @override
  Widget build(BuildContext context) {
    final wide = !ScreenSizeX.of(context).isMobile;
    final unlimited =
        plan.limits.isNotEmpty &&
        plan.limits.values.every((limit) => limit == null);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          'pricing.trial'.trParams({'days': '${plan.durationDays}'}),
          role: TextRole.headingLG,
          color: LandingColors.textPrimary,
        ),
        const SizedBox(height: 4.0),
        CustomText(
          (unlimited ? 'pricing.trial_unlimited' : 'pricing.trial_note').tr,
          role: TextRole.bodyLG,
          color: LandingColors.textSecondary,
        ),
      ],
    );
    final button = AppButton(
      label: 'pricing.start'.tr,
      onPressed: MedDeskActions.openRegistration,
    );
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: wide ? 32.0 : 22.0,
        vertical: 24.0,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFDCEBF1),
        borderRadius: BorderRadius.circular(20.0),
      ),
      child: wide
          ? Row(
              children: [
                Expanded(child: text),
                const SizedBox(width: 24.0),
                button,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [text, const SizedBox(height: 18.0), button],
            ),
    );
  }
}

class PricingCard extends StatelessWidget {
  const PricingCard({
    super.key,
    required this.plan,
    required this.features,
    this.best = false,
    this.aligned = false,
  });

  final PlanEntity plan;
  final List<PlanFeatureEntity> features;

  /// Costs the least per month of all paid plans.
  final bool best;

  /// Stands in a row with other cards and shares their height.
  final bool aligned;

  static const double _tab = 40.0;

  @override
  Widget build(BuildContext context) {
    final ink = best ? Colors.white : LandingColors.textPrimary;
    final soft = best ? LandingColors.onNight : LandingColors.textSecondary;
    final rule = best
        ? Colors.white.withValues(alpha: 0.18)
        : LandingColors.borderSubtle;
    final perMonth = _perMonth(plan);
    final included = {for (final feature in plan.features) feature.key};

    final card = Container(
      padding: const EdgeInsets.all(26.0),
      decoration: BoxDecoration(
        color: best ? LandingColors.accent : LandingColors.surfaceElevated,
        borderRadius: BorderRadius.circular(20.0),
        border: best ? null : Border.all(color: const Color(0xFFD3E0E6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: CustomText(
                  plan.localizedName(Get.locale?.languageCode ?? 'ar'),
                  role: TextRole.headingMD,
                  color: ink,
                  maxLines: 1,
                ),
              ),
              if (plan.hasDiscount) ...[
                const SizedBox(width: 8.0),
                _Saving(plan: plan, inverse: best),
              ],
            ],
          ),
          const SizedBox(height: 18.0),
          if (aligned || plan.hasDiscount)
            SizedBox(
              height: 24.0,
              child: plan.hasDiscount
                  ? Text(
                      '${_money(plan.price)} ${_currency(plan.currency)}',
                      style: AppTextStyles.of(context, TextRole.bodyMD)
                          .copyWith(
                            color: soft,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: soft,
                            decorationThickness: 1.5,
                          ),
                    )
                  : null,
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    plan.finalPrice == 0
                        ? 'pricing.free'.tr
                        : _money(plan.finalPrice),
                    style: TextStyle(
                      fontFamily: plan.finalPrice == 0 ? 'URW' : 'Montserrat',
                      fontSize: 46.0,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ),
              ),
              if (plan.finalPrice != 0) ...[
                const SizedBox(width: 8.0),
                CustomText(
                  _currency(plan.currency),
                  role: TextRole.headingSM,
                  color: soft,
                ),
              ],
              const SizedBox(width: 10.0),
              CustomText(
                '/ ${'pricing.duration'.trParams({'days': '${plan.durationDays}'})}',
                role: TextRole.bodyMD,
                color: soft,
              ),
            ],
          ),
          const SizedBox(height: 4.0),
          CustomText(
            perMonth == 0
                ? ''
                : 'pricing.per_month'.trParams({
                    'value': '${perMonth.round()}',
                    'currency': _currency(plan.currency),
                  }),
            role: TextRole.bodyMD,
            color: soft,
          ),
          const SizedBox(height: 20.0),
          AppButton(
            label: 'pricing.start'.tr,
            onPressed: MedDeskActions.openRegistration,
            variant: best ? AppButtonVariant.inverse : AppButtonVariant.primary,
          ),
          const SizedBox(height: 22.0),
          for (final limit in plan.limits.entries)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 9.0),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: rule)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: CustomText(
                      'pricing.${limit.key}'.tr,
                      role: TextRole.bodyMD,
                      color: soft,
                    ),
                  ),
                  CustomText(
                    limit.value == null
                        ? 'pricing.unlimited'.tr
                        : limit.value == 0
                        ? 'pricing.not_included'.tr
                        : '${limit.value}',
                    role: TextRole.bodyMD,
                    color: ink,
                    fontWeight: FW.bold,
                  ),
                ],
              ),
            ),
          Divider(color: rule, height: 1.0),
          const SizedBox(height: 18.0),
          for (final feature in features)
            _FeatureRow(
              feature: feature,
              included: included.contains(feature.key),
              ink: ink,
              soft: soft,
              inverse: best,
            ),
        ],
      ),
    );

    if (!best) {
      return Padding(
        padding: EdgeInsets.only(top: aligned ? _tab : 0),
        child: card,
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF26708B),
        borderRadius: BorderRadius.circular(20.0),
        boxShadow: [
          BoxShadow(
            color: LandingColors.accent.withValues(alpha: 0.26),
            blurRadius: 40.0,
            offset: const Offset(0, 20.0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _tab,
            child: Center(
              child: CustomText(
                'pricing.best'.tr,
                role: TextRole.bodyMD,
                color: Colors.white,
                fontWeight: FW.bold,
              ),
            ),
          ),
          if (aligned) Expanded(child: card) else card,
        ],
      ),
    );
  }
}

class _Saving extends StatelessWidget {
  const _Saving({required this.plan, required this.inverse});

  final PlanEntity plan;
  final bool inverse;

  @override
  Widget build(BuildContext context) {
    final value = _money(plan.discountValue);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 3.0),
      decoration: BoxDecoration(
        color: inverse ? Colors.white : const Color(0xFFDDF3E7),
        borderRadius: BorderRadius.circular(99.0),
      ),
      child: CustomText(
        plan.discountType == 'percentage'
            ? 'pricing.discount_percentage'.trParams({'value': value})
            : 'pricing.discount_fixed'.trParams({
                'value': value,
                'currency': _currency(plan.currency),
              }),
        role: TextRole.bodySM,
        color: VisitStage.done.deep,
        fontWeight: FW.bold,
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.feature,
    required this.included,
    required this.ink,
    required this.soft,
    required this.inverse,
  });

  final PlanFeatureEntity feature;
  final bool included;
  final Color ink;
  final Color soft;
  final bool inverse;

  String get _label {
    final translationKey = 'pricing.feature.${feature.key}';
    final translated = translationKey.tr;
    return translated == translationKey ? feature.name : translated;
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: included ? null : 'pricing.not_included'.tr,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        children: [
          Icon(
            included ? Icons.check_rounded : Icons.remove_rounded,
            color: !included
                ? soft
                : inverse
                ? const Color(0xFF7FE0AE)
                : VisitStage.done.deep,
            size: 19.0,
          ),
          const SizedBox(width: 10.0),
          Expanded(
            child: CustomText(
              _label,
              role: TextRole.bodyMD,
              color: included ? ink : soft,
            ),
          ),
        ],
      ),
    ),
  );
}
