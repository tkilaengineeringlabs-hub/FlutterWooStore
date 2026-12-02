import 'package:ecommerce_app/core/theme/app_colors.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/features/home/presentation/widgets/home_secondary_banners.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final width in [360.0, 390.0, 430.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets('secondary banners at $width dp, text scale $scale',
          (tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(MaterialApp(
          theme: AppTheme.darkTheme,
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: const Scaffold(body: HomeSecondaryBanners()),
          ),
        ));
        await tester.pumpAndSettle();
        final coverage =
            tester.getRect(find.byKey(const ValueKey('home-coverage-banner')));
        final outlet =
            tester.getRect(find.byKey(const ValueKey('home-outlet-banner')));
        for (final banner in [coverage, outlet]) {
          expect(banner.left, 13);
          expect(banner.right, width - 13);
          expect(banner.height, lessThan(110));
        }
        expect(coverage.width / coverage.height, closeTo(4, 0.001));
        expect(outlet.width / outlet.height, closeTo(700 / 165, 0.001));
        expect(outlet.top - coverage.bottom, 12);
        expect(find.byType(SecondaryBanner), findsNWidgets(2));
        expect(find.byType(SvgPicture), findsNWidgets(2));
        for (final element in find.byType(SecondaryBanner).evaluate()) {
          final banner = element.widget as SecondaryBanner;
          expect(banner.assetPath, startsWith('assets/banners/cannaland_'));
          expect(banner.semanticLabel.toLowerCase(), contains('demostración'));
        }
        for (final element in find.byType(SvgPicture).evaluate()) {
          expect((element.widget as SvgPicture).fit, BoxFit.contain);
        }
        final frames = find.byWidgetPredicate(
            (w) => w is Container && w.clipBehavior == Clip.antiAlias);
        expect(frames, findsNWidgets(2));
        for (final element in frames.evaluate()) {
          final decoration =
              (element.widget as Container).decoration as BoxDecoration;
          expect(decoration.borderRadius, BorderRadius.circular(13));
          expect(decoration.color, AppColors.background);
          expect((decoration.border as Border).top.color, AppColors.border);
        }
        expect(
            find.text('Solo información · sin envíos reales'), findsOneWidget);
        expect(find.text('Colección demo · sin venta real'), findsOneWidget);
        expect(find.byType(InkWell), findsNothing);
        expect(find.byType(IconButton), findsNothing);
        final labels = find.byWidgetPredicate((w) =>
            w is Semantics &&
            (w.properties.label?.contains('demostración') ?? false));
        expect(labels, findsNWidgets(2));
        for (final element in labels.evaluate()) {
          expect((element.widget as Semantics).properties.onTap, isNull);
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
