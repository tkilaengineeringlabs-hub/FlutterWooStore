import 'package:ecommerce_app/core/theme/app_colors.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/core/widgets/bottom_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  const routes = ['/home', '/categories/all', '/wishlist', '/cart', '/profile'];
  const labels = ['Inicio', 'Categorías', 'Favoritos', 'Carrito', 'Cuenta'];
  for (final width in [360.0, 390.0, 430.0]) {
    testWidgets('fixed navigation, routes and safe area at $width dp',
        (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final router = GoRouter(initialLocation: '/home', routes: [
        for (final route in routes)
          GoRoute(
              path: route,
              builder: (context, state) => MediaQuery(
                    data: MediaQueryData(
                        size: Size(width, 800),
                        padding: const EdgeInsets.only(bottom: 24),
                        textScaler: const TextScaler.linear(1.6)),
                    child: Scaffold(
                        body:
                            ListView(children: const [SizedBox(height: 1600)]),
                        bottomNavigationBar: BottomNavigation()),
                  )),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(
          MaterialApp.router(theme: AppTheme.darkTheme, routerConfig: router));
      await tester.pumpAndSettle();
      expect(find.byType(BottomNavigation), findsOneWidget);
      final initialY = tester.getTopLeft(find.byType(BottomNavigation)).dy;
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byType(BottomNavigation)).dy, initialY);
      for (var i = 0; i < labels.length; i++) {
        await tester.tap(find.byKey(ValueKey('bottom-nav-${labels[i]}')));
        await tester.pumpAndSettle();
        expect(router.routeInformationProvider.value.uri.path, routes[i]);
        final label = tester.widget<Text>(find.text(labels[i]));
        expect(label.style?.color, AppColors.primary);
        expect(tester.getBottomLeft(find.text(labels[i])).dy,
            lessThanOrEqualTo(776));
        for (var j = 0; j < labels.length; j++) {
          if (i != j) {
            expect(tester.widget<Text>(find.text(labels[j])).style?.color,
                AppColors.textPrimary);
          }
        }
        expect(tester.takeException(), isNull);
      }
    });
  }
}
