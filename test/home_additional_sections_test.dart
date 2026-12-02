import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/features/home/presentation/widgets/home_best_sellers_section.dart';
import 'package:ecommerce_app/features/home/presentation/widgets/home_brands_section.dart';
import 'package:ecommerce_app/features/home/presentation/widgets/home_help_section.dart';
import 'package:ecommerce_app/features/home/presentation/widgets/home_new_arrivals_section.dart';
import 'package:ecommerce_app/features/products/domain/entities/product.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Product _product(int id) => Product(
      id: id,
      name: 'Producto ficticio de demostración $id',
      slug: 'demo-$id',
      permalink: '',
      description: '',
      shortDescription: '',
      price: '79.00',
      regularPrice: '99.00',
      salePrice: '79.00',
      imageUrls: const [],
      categories: const [],
      attributes: const [],
      stockStatus: 'instock',
      priceHtml: '',
    );

void main() {
  for (final width in [360.0, 390.0, 430.0]) {
    testWidgets('new Home sections fit at ${width.toInt()} dp', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HomeNewArrivalsSection(products: [_product(1), _product(2)]),
                HomeBestSellersSection(
                    products: List.generate(5, (index) => _product(index + 3))),
                const HomeBrandsSection(),
                const HomeHelpSection(),
              ],
            ),
          ),
        ),
      ));
      await tester.pump();

      expect(find.text('Novedades'), findsOneWidget);
      expect(find.text('Más vendidos'), findsOneWidget);
      expect(find.text('Marcas destacadas'), findsOneWidget);
      expect(find.text('Centro de ayuda'), findsOneWidget);
      expect(find.text('NUEVO'), findsNWidgets(2));
      expect(find.text('CC'), findsNothing);
      expect(find.text('BOTÁNICA'), findsNothing);
      expect(find.byTooltip('CannaCraft'), findsOneWidget);
      expect(find.byIcon(Icons.spa_outlined), findsOneWidget);
      expect(find.text('Soporte'), findsOneWidget);
      expect(find.text('Seguimiento de pedidos'), findsOneWidget);
      expect(find.text('Preguntas frecuentes'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
