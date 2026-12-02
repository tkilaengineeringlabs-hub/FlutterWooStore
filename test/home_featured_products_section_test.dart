import 'package:ecommerce_app/core/demo/demo_adapter.dart';
import 'package:ecommerce_app/core/theme/app_colors.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/core/widgets/cannaland_product_card.dart';
import 'package:ecommerce_app/features/home/presentation/widgets/home_featured_products_section.dart';
import 'package:ecommerce_app/features/products/data/models/product_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final products = DemoAdapter.products.take(4).map((data) {
    final copy = Map<String, dynamic>.from(data);
    copy['name'] =
        'Audífonos de demostración con nombre muy largo para destacados ${data['id']}';
    return ProductModel.fromJson(copy).toEntity();
  }).toList();
  for (final width in [360.0, 390.0, 430.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets('featured two-column layout at $width dp, text scale $scale',
          (tester) async {
        tester.view.physicalSize = Size(width, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(MaterialApp(
          theme: AppTheme.darkTheme,
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Scaffold(
                body: SingleChildScrollView(
                    child: HomeFeaturedProductsSection(products: products))),
          ),
        ));
        await tester.pumpAndSettle();
        expect(find.text('Productos destacados'), findsOneWidget);
        expect(find.text('Ver todas'), findsOneWidget);
        expect(find.byType(CannalandProductCard), findsNWidgets(2));
        final first = tester.getRect(find.byType(CannalandProductCard).first);
        final last = tester.getRect(find.byType(CannalandProductCard).last);
        expect(first.left, 13);
        expect(last.right, width - 13);
        expect(first.top, last.top);
        expect(last.left - first.right, 10);
        expect(first.height, greaterThan(first.width));
        expect(find.text('DESTACADO'), findsNWidgets(2));
        final label = tester.getRect(find.text('DESTACADO').first);
        expect(label.left, greaterThanOrEqualTo(first.left));
        expect(label.right, lessThanOrEqualTo(first.right));
        final discount = tester.getRect(find
            .byWidgetPredicate(
                (w) => w is Text && (w.data?.startsWith('-') ?? false))
            .first);
        expect(label.top, greaterThan(discount.bottom));
        final badge = tester.widget<DecoratedBox>(find
            .ancestor(
                of: find.text('DESTACADO').first,
                matching: find.byType(DecoratedBox))
            .first);
        expect(
            (badge.decoration as BoxDecoration).color, AppColors.featuredBadge);
        expect(find.text('4.8'), findsOneWidget);
        expect(find.text('4.6'), findsOneWidget);
        for (final element in find.byType(CannalandProductCard).evaluate()) {
          expect((element.widget as CannalandProductCard).isFeatured, isTrue);
        }
        await tester.tap(find.byTooltip('Marcar favorito demo').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ver todas'));
        await tester.pumpAndSettle();
        expect(find.byType(CannalandProductCard), findsNWidgets(4));
        expect(find.text('DESTACADO'), findsNWidgets(4));
        expect(find.byTooltip('Quitar favorito demo'), findsOneWidget);
        await tester.tap(find.text('Ver menos'));
        await tester.pumpAndSettle();
        expect(find.byType(CannalandProductCard), findsNWidgets(2));
        expect(tester.takeException(), isNull);
      });
    }
  }
  testWidgets('featured badge is opt-in and empty section is hidden',
      (tester) async {
    expect(CannalandProductCard(product: products.first).isFeatured, isFalse);
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: HomeFeaturedProductsSection(products: []))));
    expect(find.text('Productos destacados'), findsNothing);
    expect(find.byType(CannalandProductCard), findsNothing);
  });
}
