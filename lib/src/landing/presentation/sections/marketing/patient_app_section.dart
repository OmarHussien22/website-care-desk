import 'dart:math' as math;

import 'package:coursaty/src/landing/presentation/widgets/molecules/screen_shot.dart';
import 'package:coursaty/src/landing/core/breakpoints/screen_size.dart';
import 'package:coursaty/src/landing/core/typography/text_role.dart';
import 'package:coursaty/src/landing/presentation/widgets/layout/anchored_section.dart';
import 'package:coursaty/src/shared/presentation/widgets/general_widgets/text/custom_text_lib.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// The patient's side, in the app itself.
class PatientAppSection extends StatelessWidget {
  const PatientAppSection({super.key});

  static const Color _field = Color(0xFFEDE8FD);
  static const Color _ink = Color(0xFF2A1A5E);
  static const Color _inkSoft = Color(0xFF55468A);

  @override
  Widget build(BuildContext context) {
    final wide = ScreenSizeX.of(context).isLaptopOrLarger;
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: CustomText(
            'mobile.title'.tr,
            role: TextRole.displayLG,
            color: _ink,
          ),
        ),
        const SizedBox(height: 18),
        CustomText(
          'mobile.subtitle'.tr,
          role: TextRole.bodyLG,
          color: _inkSoft,
        ),
        const SizedBox(height: 28),
        for (final key in const [
          'mobile.item1',
          'mobile.item2',
          'mobile.item3',
        ])
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: _ink.withValues(alpha: 0.16)),
              ),
            ),
            child: CustomText(key.tr, role: TextRole.headingSM, color: _ink),
          ),
        const SizedBox(height: 12),
        CustomText('mobile.soon'.tr, role: TextRole.bodyMD, color: _inkSoft),
      ],
    );
    return AnchoredSection(
      sectionId: 'mobile',
      background: _field,
      child: wide
          ? Row(
              children: [
                Expanded(flex: 5, child: copy),
                const SizedBox(width: 64),
                const Expanded(flex: 7, child: _Phones()),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [copy, const SizedBox(height: 40), const _Phones()],
            ),
    );
  }
}

class _Phones extends StatelessWidget {
  const _Phones();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final room = math.min(box.maxWidth, 780.0);
      final front = room * 0.42;
      final back = room * 0.34;
      final height = PhoneFrame.heightFor(front) + 8;
      return Center(
        child: SizedBox(
          width: room,
          height: height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PositionedDirectional(
                start: 0,
                bottom: 0,
                child: PhoneFrame(
                  'app_home',
                  labelKey: 'shot.app_home',
                  width: back,
                ),
              ),
              PositionedDirectional(
                end: 0,
                bottom: 0,
                child: PhoneFrame(
                  'app_bookings',
                  labelKey: 'shot.app_bookings',
                  width: back,
                ),
              ),
              PhoneFrame('app_alarm', labelKey: 'shot.app_alarm', width: front),
            ],
          ),
        ),
      );
    },
  );
}
