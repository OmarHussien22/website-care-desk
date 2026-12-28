import 'package:coursaty/src/landing/core/theme/landing_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Lets the first screen finish before the pictures below it start loading.
final ValueNotifier<bool> _belowFoldReady = ValueNotifier(false);

/// A real capture of MedDesk, in the language of the page.
///
/// Files live in `assets/images/screens/<name>_<ar|en>.webp`.
class ScreenShot extends StatelessWidget {
  const ScreenShot(
    this.name, {
    super.key,
    required this.labelKey,
    this.ratio = 1440 / 900,
    this.crop,
    this.firstScreen = false,
  });

  /// The dashboard page without its side menu, so the content reads larger.
  const ScreenShot.content(
    this.name, {
    super.key,
    required this.labelKey,
    this.crop = const Size(0.807, 0.885),
  }) : ratio = 1440 / 900,
       firstScreen = false;

  final String name;
  final String labelKey;

  /// Width / height of the file.
  final double ratio;

  /// Kept share of the width and height, measured from the end and the bottom.
  final Size? crop;
  final bool firstScreen;

  double get shownRatio =>
      crop == null ? ratio : ratio * crop!.width / crop!.height;

  @override
  Widget build(BuildContext context) {
    final language = Directionality.of(context) == TextDirection.rtl
        ? 'ar'
        : 'en';
    Widget picture() => Image.asset(
      'assets/images/screens/${name}_$language.webp',
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      semanticLabel: labelKey.tr,
      errorBuilder: (_, _, _) => const SizedBox.expand(),
      frameBuilder: (_, child, frame, _) {
        if (firstScreen && frame != null && !_belowFoldReady.value) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _belowFoldReady.value = true,
          );
        }
        return child;
      },
    );

    Widget image = AspectRatio(
      aspectRatio: ratio,
      child: firstScreen
          ? picture()
          : ValueListenableBuilder<bool>(
              valueListenable: _belowFoldReady,
              builder: (_, ready, _) => ready ? picture() : const SizedBox(),
            ),
    );
    if (crop case final kept?) {
      final whole = image;
      image = AspectRatio(
        aspectRatio: shownRatio,
        child: LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth / kept.width;
            return ClipRect(
              child: OverflowBox(
                alignment: AlignmentDirectional.bottomEnd,
                minWidth: width,
                maxWidth: width,
                minHeight: width / ratio,
                maxHeight: width / ratio,
                child: whole,
              ),
            );
          },
        ),
      );
    }
    return ColoredBox(color: const Color(0xFFF3F6F2), child: image);
  }
}

/// Rounded sheet with a grounded shadow, for dashboard captures.
class ScreenSheet extends StatelessWidget {
  const ScreenSheet({super.key, required this.child, this.radius = 14});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: LandingColors.night.withValues(alpha: 0.34),
          blurRadius: 48,
          offset: const Offset(0, 24),
        ),
      ],
    ),
    child: ClipRRect(borderRadius: BorderRadius.circular(radius), child: child),
  );
}

/// The patient app inside a phone body. [width] is the outer width.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame(
    this.name, {
    super.key,
    required this.labelKey,
    required this.width,
    this.firstScreen = false,
  });

  final String name;
  final String labelKey;
  final double width;
  final bool firstScreen;

  static const double _ratio = 760 / 1653;

  /// Outer height of a phone this wide.
  static double heightFor(double width) =>
      width * 0.944 / _ratio + width * 0.056;

  static double widthFor(double height) => height / (0.944 / _ratio + 0.056);

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    padding: EdgeInsets.all(width * 0.028),
    decoration: BoxDecoration(
      color: const Color(0xFF05131B),
      borderRadius: BorderRadius.circular(width * 0.155),
      border: Border.all(color: const Color(0xFF3C5563), width: 1),
      boxShadow: [
        BoxShadow(
          color: LandingColors.night.withValues(alpha: 0.42),
          blurRadius: 40,
          offset: const Offset(0, 22),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(width * 0.128),
      child: ScreenShot(
        name,
        labelKey: labelKey,
        ratio: _ratio,
        firstScreen: firstScreen,
      ),
    ),
  );
}

/// Five segments, one per appointment state: the thread that runs through the
/// page. With [progress] (0 to 5) it fills as the visit advances.
class StageStrip extends StatelessWidget {
  const StageStrip({super.key, this.height = 6, this.progress});

  final double height;
  final double? progress;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      child: Row(
        children: [
          for (final stage in VisitStage.values)
            Expanded(
              child: progress == null
                  ? ColoredBox(color: stage.hue, child: const SizedBox.expand())
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(height),
                        child: LinearProgressIndicator(
                          value: (progress! - stage.index).clamp(0.0, 1.0),
                          minHeight: height,
                          color: Colors.white,
                          backgroundColor: Colors.white24,
                        ),
                      ),
                    ),
            ),
        ],
      ),
    ),
  );
}
