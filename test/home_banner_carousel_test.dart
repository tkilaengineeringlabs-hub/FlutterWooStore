import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:ecommerce_app/core/theme/app_colors.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/features/home/presentation/widgets/home_banner_carousel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Finder indicator(int index) =>
    find.byKey(ValueKey('home-banner-indicator-$index'));

void expectActive(WidgetTester tester, int active) {
  for (var i = 0; i < 3; i++) {
    final widget = tester.widget<AnimatedContainer>(indicator(i));
    expect(tester.getSize(indicator(i)), Size(i == active ? 33 : 21, 7));
    expect((widget.decoration as BoxDecoration).color,
        i == active ? AppColors.primary : const Color(0xFF707070));
  }
}

void main() {
  for (final width in [360.0, 390.0, 430.0]) {
    testWidgets('carousel proportions and swipe at $width dp', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.darkTheme,
        home: const Scaffold(body: HomeBannerCarousel()),
      ));
      await tester.pumpAndSettle();
      final viewport =
          tester.getRect(find.byKey(const ValueKey('home-banner-viewport')));
      expect(viewport.left, 13);
      expect(viewport.right, width - 13);
      expect(viewport.width / viewport.height, closeTo(3.65, 0.001));
      final clip = tester.widget<ClipRRect>(
          find.byKey(const ValueKey('home-banner-viewport')));
      expect(clip.borderRadius, BorderRadius.circular(14));
      expectActive(tester, 0);
      expect(
          tester.getRect(indicator(1)).left -
              tester.getRect(indicator(0)).right,
          5);
      expect(
          (tester.getRect(indicator(0)).left +
                  tester.getRect(indicator(2)).right) /
              2,
          closeTo(width / 2, 0.01));
      for (final next in [1, 2, 0]) {
        await tester.drag(find.byType(CarouselSlider), Offset(-width * 0.7, 0));
        await tester.pumpAndSettle();
        expectActive(tester, next);
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('autoplay advances after five seconds and cancels on dispose',
      (tester) async {
    await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: HomeBannerCarousel())));
    final options =
        tester.widget<CarouselSlider>(find.byType(CarouselSlider)).options;
    expect(options.autoPlayInterval, const Duration(seconds: 5));
    expectActive(tester, 0);
    await tester.pump(const Duration(milliseconds: 4999));
    expectActive(tester, 0);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 300));
    expectActive(tester, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 6));
    expect(tester.takeException(), isNull);
  });
}
