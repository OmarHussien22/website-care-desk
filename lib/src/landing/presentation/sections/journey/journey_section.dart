import 'dart:math' as math;

import 'package:coursaty/src/landing/core/breakpoints/screen_size.dart';
import 'package:coursaty/src/landing/core/scrolling/landing_scroll_controller.dart';
import 'package:coursaty/src/landing/core/spacing/app_spacing.dart';
import 'package:coursaty/src/landing/core/theme/landing_colors.dart';
import 'package:coursaty/src/landing/core/typography/text_role.dart';
import 'package:coursaty/src/landing/presentation/sections/journey/journey_visuals.dart';
import 'package:coursaty/src/landing/presentation/widgets/layout/anchored_section.dart';
import 'package:coursaty/src/landing/presentation/widgets/layout/max_content_width.dart';
import 'package:coursaty/src/landing/presentation/widgets/layout/section_wrapper.dart';
import 'package:coursaty/src/landing/presentation/widgets/molecules/screen_shot.dart';
import 'package:coursaty/src/shared/presentation/widgets/general_widgets/text/custom_text_lib.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// One visit, told through the five appointment states of the product.
///
/// On a large enough screen it stays in place while scrolling moves the visit
/// forward. Small or short screens, and reduced motion, get the same five
/// stages one below the other.
class JourneySection extends StatelessWidget {
  const JourneySection({super.key});

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final pinned =
        screen.width >= 1024 &&
        screen.height >= 600 &&
        !MediaQuery.disableAnimationsOf(context);
    return SectionRegion(
      sectionId: 'journey',
      child: Column(
        children: [
          SectionWrapper(
            background: LandingColors.surfaceElevated,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: CustomText(
                        'journey.title'.tr,
                        role: TextRole.displayLG,
                        color: LandingColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    CustomText(
                      'journey.subtitle'.tr,
                      role: TextRole.bodyLG,
                      color: LandingColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (pinned) const _PinnedJourney() else const _StackedJourney(),
        ],
      ),
    );
  }
}

class _StackedJourney extends StatelessWidget {
  const _StackedJourney();

  @override
  Widget build(BuildContext context) {
    final wide = ScreenSizeX.of(context).isLaptopOrLarger;
    return Column(
      children: [
        for (final stage in VisitStage.values)
          Container(
            color: stage.deep,
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.page.resolve(context),
              vertical: AppSpacing.xl.resolve(context) + 8,
            ),
            child: MaxContentWidth(
              child: wide
                  ? Row(
                      children: [
                        Expanded(flex: 4, child: _StageCopy(stage: stage)),
                        const SizedBox(width: 56),
                        Expanded(
                          flex: 7,
                          child: SizedBox(
                            height: 520,
                            child: JourneyVisual(stage: stage),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _StageCopy(stage: stage),
                        const SizedBox(height: 32),
                        JourneyMobileVisual(stage: stage),
                      ],
                    ),
            ),
          ),
      ],
    );
  }
}

class _StageCopy extends StatelessWidget {
  const _StageCopy({required this.stage});

  final VisitStage stage;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CustomText(
        stage.titleKey.tr,
        role: TextRole.headingLG,
        color: Colors.white,
      ),
      const SizedBox(height: 12),
      CustomText(
        stage.descKey.tr,
        role: TextRole.bodyLG,
        color: Color.lerp(Colors.white, stage.hue, 0.14),
      ),
      const SizedBox(height: 18),
      _StateTag(stage: stage),
    ],
  );
}

/// The appointment's state exactly as the dashboard names it.
class _StateTag extends StatelessWidget {
  const _StateTag({required this.stage});

  final VisitStage stage;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: stage.hue,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: CustomText(
            stage.stateKey.tr,
            role: TextRole.bodySM,
            color: stage.deep,
          ),
        ),
      ],
    ),
  );
}

class _PinnedJourney extends StatefulWidget {
  const _PinnedJourney();

  @override
  State<_PinnedJourney> createState() => _PinnedJourneyState();
}

class _PinnedJourneyState extends State<_PinnedJourney> {
  final GlobalKey _track = GlobalKey();
  final ValueNotifier<double> _progress = ValueNotifier(0);
  final ValueNotifier<int> _active = ValueNotifier(0);
  late final ScrollController _scroll =
      Get.find<LandingScrollController>().scrollController;

  static const int _count = 5;
  double _height = 0;

  /// Scroll distance one stage stays on screen.
  double get _step => _height * 0.72;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void dispose() {
    _scroll.removeListener(_update);
    _progress.dispose();
    _active.dispose();
    super.dispose();
  }

  /// Where the track begins on the page. Read after layout, because during a
  /// scroll event the boxes still sit where the previous frame put them.
  double? _start;

  void _measure() {
    final box = mounted ? _track.currentContext?.findRenderObject() : null;
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final start = box.localToGlobal(Offset.zero).dy + _scroll.offset;
    if (_start != null && (start - _start!).abs() < 0.5) return;
    _start = start;
    _update();
  }

  void _update() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final start = _start;
    if (start == null || _step == 0) return;
    final value = ((_scroll.offset - start) / _step).clamp(
      0.0,
      _count.toDouble(),
    );
    _progress.value = value;
    _active.value = math.min(value.floor(), _count - 1);
  }

  void _goTo(int index) {
    final start = _start;
    if (start == null) return;
    _scroll.animateTo(
      start + (index + 0.45) * _step,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    if (height != _height) {
      _height = height;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _measure();
        _update();
      });
    }
    return SizedBox(
      key: _track,
      height: _height + _step * _count,
      child: Flow(
        delegate: _PinDelegate(
          scrollable: Scrollable.of(context),
          height: _height,
        ),
        children: [
          _PinnedStage(progress: _progress, active: _active, onSelect: _goTo),
        ],
      ),
    );
  }
}

/// Holds its child against the top of the viewport while the track passes.
/// It works at paint time, so the child never lags behind the scroll.
class _PinDelegate extends FlowDelegate {
  _PinDelegate({required this.scrollable, required this.height})
    : super(repaint: scrollable.position);

  final ScrollableState scrollable;
  final double height;

  @override
  Size getSize(BoxConstraints constraints) => constraints.biggest;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints.tightFor(width: constraints.maxWidth, height: height);

  @override
  void paintChildren(FlowPaintingContext context) {
    final viewport = scrollable.context.findRenderObject()! as RenderBox;
    final track = context as RenderBox;
    final top = track.localToGlobal(Offset.zero, ancestor: viewport).dy;
    final shift = (-top).clamp(0.0, context.size.height - height);
    context.paintChild(0, transform: Matrix4.translationValues(0, shift, 0));
  }

  @override
  bool shouldRepaint(_PinDelegate oldDelegate) =>
      oldDelegate.scrollable != scrollable || oldDelegate.height != height;
}

class _PinnedStage extends StatelessWidget {
  const _PinnedStage({
    required this.progress,
    required this.active,
    required this.onSelect,
  });

  final ValueNotifier<double> progress;
  final ValueNotifier<int> active;
  final ValueChanged<int> onSelect;

  /// Field colour: steady inside a stage, blending around each change.
  static Color _field(double value) {
    const stages = VisitStage.values;
    final index = math.min(value.floor(), stages.length - 1);
    final next = math.min(index + 1, stages.length - 1);
    final blend = ((value - index - 0.8) / 0.2).clamp(0.0, 1.0);
    return Color.lerp(stages[index].deep, stages[next].deep, blend)!;
  }

  /// How present a stage's picture is: 1 in its middle, 0 outside.
  static double _presence(int index, double value) {
    final enter = index == 0
        ? 1.0
        : ((value - index + 0.12) / 0.2).clamp(0.0, 1.0);
    final leave = index == VisitStage.values.length - 1
        ? 1.0
        : ((index + 0.96 - value) / 0.16).clamp(0.0, 1.0);
    return math.min(enter, leave);
  }

  @override
  Widget build(BuildContext context) {
    final page = AppSpacing.page.resolve(context);
    return ValueListenableBuilder<double>(
      valueListenable: progress,
      builder: (context, value, child) =>
          ColoredBox(color: _field(value), child: child),
      child: Padding(
        padding: EdgeInsets.fromLTRB(page, 104, page, 28),
        child: MaxContentWidth(
          child: Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: LayoutBuilder(
                        // Short windows shrink the list instead of cutting it.
                        builder: (context, box) => FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: SizedBox(
                            width: box.maxWidth,
                            child: ValueListenableBuilder<int>(
                              valueListenable: active,
                              builder: (context, current, _) => Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final stage in VisitStage.values)
                                    _StageRow(
                                      stage: stage,
                                      active: stage.index == current,
                                      onTap: () => onSelect(stage.index),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                    Expanded(
                      flex: 8,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          for (final stage in VisitStage.values)
                            ValueListenableBuilder<double>(
                              valueListenable: progress,
                              child: RepaintBoundary(
                                child: JourneyVisual(stage: stage),
                              ),
                              builder: (context, value, child) {
                                final shown = _presence(stage.index, value);
                                final below = value < stage.index + 0.5;
                                return IgnorePointer(
                                  ignoring: shown == 0,
                                  child: Opacity(
                                    opacity: shown,
                                    child: Transform.translate(
                                      offset: Offset(
                                        0,
                                        (1 - shown) * (below ? 72 : -40),
                                      ),
                                      child: child,
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ValueListenableBuilder<double>(
                valueListenable: progress,
                builder: (_, value, _) =>
                    StageStrip(height: 5, progress: value),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.stage,
    required this.active,
    required this.onTap,
  });

  final VisitStage stage;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: active,
    child: TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        alignment: AlignmentDirectional.centerStart,
        visualDensity: VisualDensity.standard,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        alignment: AlignmentDirectional.topStart,
        child: active
            ? _StageCopy(stage: stage)
            : SizedBox(
                width: double.infinity,
                child: CustomText(
                  stage.titleKey.tr,
                  role: TextRole.headingSM,
                  color: Colors.white.withValues(alpha: 0.78),
                  maxLines: 1,
                  isOverFlow: true,
                ),
              ),
      ),
    ),
  );
}
