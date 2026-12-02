import 'package:ecommerce_app/core/demo/demo_adapter.dart';
import 'package:ecommerce_app/core/theme/app_colors.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/core/widgets/cannaland_product_card.dart';
import 'package:ecommerce_app/features/home/presentation/widgets/home_promotions_section.dart';
import 'package:ecommerce_app/features/products/data/models/product_model.dart';
import 'package:ecommerce_app/features/products/domain/entities/product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

List<Product> demoProducts() => List.generate(4, (index) {
      final data = Map<String, dynamic>.from(DemoAdapter.products[index]);
      data['name'] =
          'Audífonos de demostración con nombre muy largo para comprobar dos líneas $index';
      if (index == 0) {
        data['price'] = '9999999.99';
        data['regular_price'] = '12345678.99';
      }
      return ProductModel.fromJson(data).toEntity();
    });

void main() {
  for (final width in [360.0, 390.0, 430.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets('vertical promotions at $width dp, text scale $scale',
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
                    child: HomePromotionsSection(products: demoProducts()))),
          ),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Promociones'), findsOneWidget);
        expect(find.byType(CannalandProductCard), findsNWidgets(2));
        final first = tester.getRect(find.byType(CannalandProductCard).first);
        final second = tester.getRect(find.byType(CannalandProductCard).last);
        expect(first.left, 13);
        expect(second.right, width - 13);
        expect(first.top, second.top);
        expect(second.left - first.right, 10);
        expect(first.height, greaterThan(first.width));
        final image = tester.getRect(find.byType(Image).first);
        final title = tester.getRect(find.text(demoProducts().first.name));
        expect(image.bottom, lessThanOrEqualTo(title.top));
        expect(
            tester.widget<Image>(find.byType(Image).first).fit, BoxFit.contain);
        expect(
            tester.widget<Text>(find.text(demoProducts().first.name)).maxLines,
            2);
        expect(find.text(r'$9999999.99'), findsOneWidget);
        final oldPrice = tester.widget<Text>(find.text(r'$12345678.99'));
        expect(oldPrice.style?.decoration, TextDecoration.lineThrough);
        expect(oldPrice.style?.color, AppColors.textSecondary);
        expect(find.text('4.8'), findsOneWidget);
        expect(
            find.byWidgetPredicate(
                (w) => w is Icon && w.color == AppColors.productRating),
            findsNWidgets(10));
        await tester.tap(find.byTooltip('Marcar favorito demo').first);
        await tester.pumpAndSettle();
        expect(find.byTooltip('Quitar favorito demo'), findsOneWidget);
        await tester.tap(find.byTooltip('Añadir a selección demo').first);
        await tester.pumpAndSettle();
        expect(find.byTooltip('Quitar selección demo'), findsOneWidget);
        await tester.tap(find.text('Ver todas'));
        await tester.pumpAndSettle();
        expect(find.byType(CannalandProductCard), findsNWidgets(4));
        expect(find.byTooltip('Quitar favorito demo'), findsOneWidget);
        await tester.tap(find.text('Ver menos'));
        await tester.pumpAndSettle();
        expect(find.byType(CannalandProductCard), findsNWidgets(2));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('rating bounds, missing image and no discount', (tester) async {
    final data = Map<String, dynamic>.from(DemoAdapter.products.first);
    data['price'] = '0';
    data['regular_price'] = '0';
    data['images'] = <dynamic>[];
    final product = ProductModel.fromJson(data).toEntity();
    for (final rating in [0.0, 5.0, 12.0]) {
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: SizedBox(
        width: 162,
        height: 212,
        child: CannalandProductCard(product: product, rating: rating),
      ))));
      await tester.pumpAndSettle();
      expect(find.text(r'$0.00'), findsOneWidget);
      expect(
          find.text(rating.clamp(0.0, 5.0).toStringAsFixed(1)), findsOneWidget);
      expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
      expect(
          find.byWidgetPredicate(
              (w) => w is Text && (w.data?.startsWith('-') ?? false)),
          findsNothing);
      expect(tester.takeException(), isNull);
    }
  });
}
