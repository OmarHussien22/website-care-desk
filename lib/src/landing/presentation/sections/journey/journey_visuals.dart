import 'dart:math' as math;

import 'package:coursaty/src/landing/core/theme/landing_colors.dart';
import 'package:coursaty/src/landing/presentation/widgets/molecules/screen_shot.dart';
import 'package:flutter/material.dart';

/// Real captures for each stage, composed to fill the space they are given.
class JourneyVisual extends StatelessWidget {
  const JourneyVisual({super.key, required this.stage});

  final VisitStage stage;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => switch (stage) {
      VisitStage.booked => _TwoPhones(box: box.biggest),
      VisitStage.confirmed => _SheetWith(
        box: box.biggest,
        sheet: const ScreenShot.content('week', labelKey: 'shot.week'),
        overlay: (height) => PhoneFrame(
          'app_bookings',
          labelKey: 'shot.app_bookings',
          width: PhoneFrame.widthFor(height),
        ),
        overlayRatio: 1 / PhoneFrame.heightFor(1),
      ),
      VisitStage.waiting => _SheetWith(
        box: box.biggest,
        sheet: const ScreenShot.content('queue', labelKey: 'shot.queue'),
      ),
      VisitStage.withDoctor => _SheetWith(
        box: box.biggest,
        sheet: const ScreenShot.content('visits', labelKey: 'shot.visits'),
      ),
      VisitStage.done => _SheetWith(
        box: box.biggest,
        sheet: const ScreenShot.content('billing', labelKey: 'shot.billing'),
        overlay: (height) => ScreenSheet(
          child: SizedBox(
            height: height,
            child: const ScreenShot(
              'invoice',
              labelKey: 'shot.invoice',
              ratio: 1000 / 1297,
            ),
          ),
        ),
        overlayRatio: 1000 / 1297,
      ),
    },
  );
}

class _TwoPhones extends StatelessWidget {
  const _TwoPhones({required this.box});

  final Size box;

  @override
  Widget build(BuildContext context) {
    final height = math.min(box.height * 0.93, 720.0);
    final width = math.min(PhoneFrame.widthFor(height), box.width * 0.42);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: PhoneFrame(
            'app_book',
            labelKey: 'shot.app_book',
            width: width,
          ),
        ),
        SizedBox(width: width * 0.14),
        Align(
          alignment: Alignment.bottomCenter,
          child: PhoneFrame('app_pay', labelKey: 'shot.app_pay', width: width),
        ),
      ],
    );
  }
}

/// A dashboard page, optionally with a second capture over its lower end.
class _SheetWith extends StatelessWidget {
  const _SheetWith({
    required this.box,
    required this.sheet,
    this.overlay,
    this.overlayRatio = 1,
  });

  final Size box;
  final ScreenShot sheet;
  final Widget Function(double height)? overlay;
  final double overlayRatio;

  @override
  Widget build(BuildContext context) {
    final ratio = sheet.shownRatio;
    final hasOverlay = overlay != null;
    final width = math.min(
      box.width,
      box.height * (hasOverlay ? 0.9 : 1) * ratio,
    );
    final height = width / ratio;
    final overlayHeight = math.min(height * 0.84, box.height * 0.8);
    return Center(
      child: SizedBox(
        width: width,
        height: math.min(box.height, height * (hasOverlay ? 1.1 : 1)),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ScreenSheet(child: sheet),
            ),
            if (overlay case final build?)
              PositionedDirectional(
                end: -12,
                bottom: 0,
                width: overlayHeight * overlayRatio,
                child: build(overlayHeight),
              ),
          ],
        ),
      ),
    );
  }
}

/// Narrow-screen captures: the phone layout of the dashboard, so text stays
/// readable at arm's length.
class JourneyMobileVisual extends StatelessWidget {
  const JourneyMobileVisual({super.key, required this.stage});

  final VisitStage stage;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = math.min(box.maxWidth, 520.0);
      final Widget child = switch (stage) {
        VisitStage.booked => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PhoneFrame(
              'app_book',
              labelKey: 'shot.app_book',
              width: width * 0.475,
            ),
            Padding(
              padding: EdgeInsets.only(top: width * 0.12),
              child: PhoneFrame(
                'app_pay',
                labelKey: 'shot.app_pay',
                width: width * 0.475,
              ),
            ),
          ],
        ),
        VisitStage.confirmed => Center(
          child: PhoneFrame(
            'app_bookings',
            labelKey: 'shot.app_bookings',
            width: width * 0.68,
          ),
        ),
        VisitStage.waiting => const _TopOf(name: 'mq', labelKey: 'shot.queue'),
        VisitStage.withDoctor => const _TopOf(
          name: 'mv',
          labelKey: 'shot.visits',
        ),
        VisitStage.done => const ScreenSheet(
          child: ScreenShot(
            'invoice',
            labelKey: 'shot.invoice',
            ratio: 1000 / 1297,
          ),
        ),
      };
      return Center(
        child: SizedBox(width: width, child: child),
      );
    },
  );
}

/// Upper part of a tall phone capture.
class _TopOf extends StatelessWidget {
  const _TopOf({required this.name, required this.labelKey});

  final String name;
  final String labelKey;

  @override
  Widget build(BuildContext context) => ScreenSheet(
    radius: 18,
    child: ClipRect(
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: 0.74,
        // Leaves out the dashboard's coloured line along the top edge.
        child: ClipRect(
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 0.995,
            child: ScreenShot(name, labelKey: labelKey, ratio: 860 / 1800),
          ),
        ),
      ),
    ),
  );
}
