import 'package:coursaty/src/landing/core/scrolling/landing_scroll_controller.dart';
import 'package:coursaty/src/landing/core/theme/landing_colors.dart';
import 'package:coursaty/src/landing/presentation/sections/footer/footer_section.dart';
import 'package:coursaty/src/landing/presentation/sections/hero/hero_section.dart';
import 'package:coursaty/src/landing/presentation/sections/journey/journey_section.dart';
import 'package:coursaty/src/landing/presentation/sections/logos/logos_section.dart';
import 'package:coursaty/src/landing/presentation/sections/marketing/marketing_sections.dart';
import 'package:coursaty/src/landing/presentation/sections/marketing/patient_app_section.dart';
import 'package:coursaty/src/landing/presentation/sections/marketing/product_section.dart';
import 'package:coursaty/src/landing/presentation/sections/marketing/steps_section.dart';
import 'package:coursaty/src/landing/presentation/sections/marketing/team_section.dart';
import 'package:coursaty/src/landing/presentation/sections/marketing/videos_section.dart';
import 'package:coursaty/src/landing/presentation/sections/pricing/pricing_section.dart';
import 'package:coursaty/src/landing/presentation/widgets/organisms/nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  /// The page in reading order. The visit comes first; everything after it
  /// answers what the visit does not show.
  static const List<Widget> sections = [
    HeroSection(),
    JourneySection(),
    ProductSection(),
    PatientAppSection(),
    TeamSection(),
    LogosSection(),
    HowItWorksSection(),
    PricingSection(),
    FaqSection(),
    VideosSection(),
    FinalCtaSection(),
    FooterSection(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: LandingColors.surfaceElevated,
    body: Stack(
      children: [
        CustomScrollView(
          controller: Get.find<LandingScrollController>().scrollController,
          slivers: [
            for (final section in sections) SliverToBoxAdapter(child: section),
          ],
        ),
        const Positioned(top: 0, left: 0, right: 0, child: LandingNavBar()),
      ],
    ),
  );
}
