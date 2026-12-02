import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/core/theme/app_theme_extension.dart';
import 'package:ecommerce_app/features/browsing_history/domain/entities/browsing_history_item.dart';
import 'package:ecommerce_app/features/browsing_history/domain/repositories/browsing_history_repository.dart';
import 'package:ecommerce_app/features/browsing_history/domain/usecases/add_product_to_history_usecase.dart';
import 'package:ecommerce_app/features/browsing_history/domain/usecases/get_browsing_history_usecase.dart';
import 'package:ecommerce_app/features/browsing_history/presentation/cubit/browsing_history_cubit.dart';
import 'package:ecommerce_app/features/cart/domain/entities/cart_item.dart';
import 'package:ecommerce_app/features/cart/domain/repositories/cart_repository.dart';
import 'package:ecommerce_app/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:ecommerce_app/features/favorites/domain/entities/favorite_item.dart';
import 'package:ecommerce_app/features/favorites/domain/repositories/favorite_repository.dart';
import 'package:ecommerce_app/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:ecommerce_app/features/products/domain/entities/product.dart';
import 'package:ecommerce_app/features/products/presentation/screens/product_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

Product _product() => const Product(
      id: 51001,
      name: 'Organizador modular de demostración',
      slug: 'organizador-demo',
      permalink: '',
      description: 'Artículo ficticio de demostración para pruebas visuales.',
      shortDescription: 'Accesorio de muestra con acabado <b>mate</b>.',
      price: '79.00',
      regularPrice: '99.00',
      salePrice: '79.00',
      imageUrls: [
        'assets/images/headset.png',
        'assets/images/address.png',
        'assets/images/welcome.png',
      ],
      categories: ['Accesorios demo'],
      attributes: [
        'Color: Verde#39EF00, Azul#0000FF',
        'Size: S, M, L',
        'Material: Acero de demostración',
      ],
      stockStatus: 'instock',
      priceHtml: '',
    );

class _CartRepository implements CartRepository {
  final items = <CartItem>[];
  @override
  Future<void> addCartItem(CartItem item) async => items.add(item);
  @override
  Future<void> clearCart() async => items.clear();
  @override
  Future<List<CartItem>> getCartItems() async => items;
  @override
  Future<void> removeCartItem(int productId) async =>
      items.removeWhere((item) => item.productId == productId);
  @override
  Future<void> removeCartItems(List<int> productIds) async =>
      items.removeWhere((item) => productIds.contains(item.productId));
}

class _FavoriteRepository implements FavoriteRepository {
  @override
  Future<bool> isFavorite(int productId) async => false;
  @override
  Future<void> addFavorite(FavoriteItem item) async {}
  @override
  Future<List<FavoriteItem>> getFavorites() async => [];
  @override
  Future<void> removeFavorite(int productId) async {}
}

class _HistoryRepository implements BrowsingHistoryRepository {
  @override
  Future<void> addProductToHistory(BrowsingHistoryItem item) async {}
  @override
  Future<void> clearBrowsingHistory() async {}
  @override
  Future<List<BrowsingHistoryItem>> getBrowsingHistory() async => [];
}

Widget _screen(double width) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => CartBloc(_CartRepository())),
        BlocProvider(create: (_) => FavoriteBloc(_FavoriteRepository())),
        BlocProvider(
          create: (_) => BrowsingHistoryCubit(
            addProductToHistoryUseCase:
                AddProductToHistoryUseCase(_HistoryRepository()),
            getBrowsingHistoryUseCase:
                GetBrowsingHistoryUseCase(_HistoryRepository()),
          ),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.darkTheme.copyWith(
          extensions: [AppThemeExtension.dark],
        ),
        home: ProductDetailsScreen(
          key: ValueKey(width),
          product: _product(),
        ),
      ),
    );

void main() {
  setUpAll(() => dotenv.testLoad(fileInput: 'DEMO_MODE=true\n'));

  testWidgets('details page adapts across mobile widths and exposes controls',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final width in [360.0, 390.0, 430.0]) {
      tester.view.physicalSize = Size(width, 740);
      await tester.pumpWidget(_screen(width));
      await tester.pumpAndSettle();

      expect(find.text('Organizador modular de demostración'), findsOneWidget);
      expect(find.byTooltip('Ampliar imagen'), findsOneWidget);
      expect(find.text('Color'), findsOneWidget);
      expect(find.text('Tamaño'), findsOneWidget);
      expect(find.byKey(const ValueKey('detail-sticky-cart')), findsOneWidget);
      final initiallySticky =
          tester.getSize(find.byKey(const ValueKey('detail-sticky-cart'))).height >
              0;
      final inlineOpacity = tester
          .widget<AnimatedOpacity>(
              find.byKey(const ValueKey('detail-inline-opacity')))
          .opacity;
      expect(
        (initiallySticky && inlineOpacity == 0) ||
            (!initiallySticky && inlineOpacity == 1),
        isTrue,
      );
      expect(tester.takeException(), isNull);

      if (width == 390) {
        await tester.tap(find.byKey(const ValueKey('product-thumbnail-2')));
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Imagen 3 de 3'), findsOneWidget);
        await tester.tap(find.byTooltip('Ampliar imagen'));
        await tester.pumpAndSettle();
        expect(find.byType(InteractiveViewer), findsOneWidget);
        await tester.tap(find.byTooltip('Cerrar imagen'));
        await tester.pumpAndSettle();
      }

      await tester.drag(
          find.byType(SingleChildScrollView).first, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(const ValueKey('detail-sticky-cart'))).height,
        greaterThan(0),
      );
      expect(
        tester
            .widget<AnimatedOpacity>(
                find.byKey(const ValueKey('detail-inline-opacity')))
            .opacity,
        0,
      );

      await tester.ensureVisible(find.byKey(const ValueKey('detail-inline-add')));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(const ValueKey('detail-sticky-cart'))).height,
        0,
      );
      expect(
        tester
            .widget<AnimatedOpacity>(
                find.byKey(const ValueKey('detail-inline-opacity')))
            .opacity,
        1,
      );

      if (width == 390) {
        await tester.ensureVisible(find.text('Especificaciones'));
        await tester.tap(find.text('Especificaciones'));
        await tester.pumpAndSettle();
        expect(find.text('Acero de demostración'), findsWidgets);

        await tester.ensureVisible(find.byTooltip('Sumar cantidad'));
        await tester.tap(find.byTooltip('Sumar cantidad'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const ValueKey('detail-inline-add')));
        await tester.pumpAndSettle();
        final cartBloc =
            tester.element(find.byType(ProductDetailsScreen)).read<CartBloc>();
        await tester.tap(find.byKey(const ValueKey('detail-inline-add')));
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pumpAndSettle();
        final cartState = cartBloc.state as CartLoaded;
        expect(cartState.items.single.quantity, 2);
        expect(find.textContaining('Agregado al carrito demo'), findsOneWidget);
      }
    }
  });
}
