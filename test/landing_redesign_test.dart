import 'package:coursaty/src/core/routers/app_routes.dart';
import 'package:coursaty/src/landing/core/animations/fade_in_on_scroll.dart';
import 'package:coursaty/src/landing/core/i18n/landing_translations.dart';
import 'package:coursaty/src/landing/core/navigation/meddesk_actions.dart';
import 'package:coursaty/src/landing/core/scrolling/landing_scroll_controller.dart';
import 'package:coursaty/src/landing/presentation/controllers/nav_bar_controller.dart';
import 'package:coursaty/src/landing/presentation/pages/landing_page.dart';
import 'package:coursaty/src/landing/presentation/widgets/organisms/nav_bar_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:visibility_detector/visibility_detector.dart';

class _Translations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'en_US': landingEnUS,
    'ar_AE': landingArAE,
  };
}

Future<void> _mount(
  WidgetTester tester,
  Size size,
  Locale locale, {
  bool still = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  Get.testMode = true;
  Get.put(LandingScrollController());
  Get.put(NavBarController());
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, _) => GetMaterialApp(
        locale: locale,
        translations: _Translations(),
        getPages: [
          GetPage(
            name: AppRoutes.landingMenu,
            page: () => const NavBarDrawer(),
          ),
          GetPage(
            name: AppRoutes.register,
            page: () => const Scaffold(body: SizedBox(key: Key('signup'))),
          ),
        ],
        home: MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: const LandingPage(),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUp(
    () => VisibilityDetectorController.instance.updateInterval = Duration.zero,
  );
  tearDown(() async {
    Get.reset();
    VisibilityDetectorController.instance.updateInterval = const Duration(
      milliseconds: 500,
    );
  });

  for (final locale in const [Locale('en', 'US'), Locale('ar', 'AE')]) {
    for (final width in [320.0, 600.0, 1024.0, 1440.0]) {
      testWidgets('Redesign fits $width in ${locale.languageCode}', (
        tester,
      ) async {
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final originalHandler = FlutterError.onError;
        FlutterError.onError = (details) {
          FlutterError.dumpErrorToConsole(details);
          originalHandler?.call(details);
        };
        await _mount(tester, Size(width, 1000), locale);
        // One in the questions, one in the footer, only with a number.
        expect(
          find.text(
            (locale.languageCode == 'ar'
                ? landingArAE
                : landingEnUS)['contact.whatsapp']!,
            skipOffstage: false,
          ),
          MedDeskActions.hasContact ? findsNWidgets(2) : findsNothing,
        );
        final exception = tester.takeException();
        FlutterError.onError = originalHandler;
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
        expect(exception, isNull);
      });
    }
  }

  for (final locale in const [Locale('en', 'US'), Locale('ar', 'AE')]) {
    testWidgets('The visit stays in place while scrolling, '
        '${locale.languageCode}', (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _mount(tester, const Size(1366, 640), locale, still: false);
      final copy = locale.languageCode == 'ar' ? landingArAE : landingEnUS;
      final scroll = Get.find<LandingScrollController>().scrollController;
      final first = find.text(copy['stage.booked.title']!);
      final step = 640 * 0.72;
      final start =
          scroll.offset +
          tester.getTopLeft(find.byType(Flow, skipOffstage: false)).dy;

      scroll.jumpTo(start + step * 0.5);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final held = tester.getTopLeft(find.text(copy['stage.done.title']!)).dy;
      expect(find.text(copy['stage.booked.desc']!), findsOneWidget);
      expect(find.text(copy['stage.done.desc']!), findsNothing);
      expect(first.hitTestable(), findsOneWidget);

      scroll.jumpTo(start + step * 0.8);
      await tester.pump();
      expect(
        tester.getTopLeft(find.text(copy['stage.done.title']!)).dy,
        moreOrLessEquals(held, epsilon: 0.5),
      );

      await tester.tap(find.text(copy['stage.done.title']!));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(copy['stage.done.desc']!), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('Mobile menu opens and registration uses the named route', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _mount(tester, const Size(375, 900), const Locale('en', 'US'));
    // The price list keeps a loading bar moving, so settling never ends here.
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }

    await tester.tap(find.byTooltip(landingEnUS['nav.menu.open']!));
    await settle();
    expect(find.byType(NavBarDrawer), findsOneWidget);
    await tester.tap(find.text(landingEnUS['nav.cta.demo']!).last);
    await settle();
    expect(find.byKey(const Key('signup')), findsOneWidget);
    expect(find.byType(NavBarDrawer), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Reduced motion renders reveal content immediately', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: FadeInOnScroll(child: SizedBox(key: Key('revealed'))),
        ),
      ),
    );
    expect(find.byKey(const Key('revealed')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(FadeInOnScroll),
        matching: find.byType(FadeTransition),
      ),
      findsNothing,
    );
  });
}
