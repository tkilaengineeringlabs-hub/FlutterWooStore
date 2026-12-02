import 'package:ecommerce_app/core/theme/app_colors.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/features/home/presentation/widgets/home_search_bar.dart';
import 'package:flutter/material.dart';
import 'dart:ui' show SemanticsAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  for (final width in [360.0, 390.0, 430.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets('search row at $width dp and text scale $scale',
          (tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var searches = 0;
        await tester.pumpWidget(MaterialApp(
          theme: AppTheme.darkTheme,
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Scaffold(body: HomeSearchBar(onSearchTap: () => searches++)),
          ),
        ));
        expect(tester.takeException(), isNull);
        expect(find.text('Buscar productos...'), findsOneWidget);
        final pill = tester.getRect(find
            .ancestor(
                of: find.byIcon(Icons.search), matching: find.byType(Material))
            .first);
        final filter = tester.getRect(find.byTooltip('Filtros no disponibles'));
        expect(pill.left, 13);
        expect(filter.right, width - 13);
        expect(pill.height, 36);
        expect(filter.size, const Size(36, 36));
        expect(filter.left - pill.right, 10);
        final material = tester.widget<Material>(find
            .ancestor(
                of: find.byIcon(Icons.search), matching: find.byType(Material))
            .first);
        expect(material.color, AppColors.surface);
        expect((material.shape as StadiumBorder).side.color, AppColors.border);
        await tester.tap(find.byIcon(Icons.mic_none_outlined));
        await tester.tap(find.byIcon(Icons.tune));
        expect(searches, 0);
        final semantics = tester.ensureSemantics();
        final voice = tester
            .getSemantics(find.byTooltip('Búsqueda por voz no disponible'));
        expect(
            voice.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
        semantics.dispose();
        await tester.tap(find.text('Buscar productos...'));
        expect(searches, 1);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('search entry uses existing GoRouter search destination',
      (tester) async {
    final router = GoRouter(initialLocation: '/home', routes: [
      GoRoute(
          path: '/home',
          builder: (context, state) => Scaffold(
                body: HomeSearchBar(onSearchTap: () => context.push('/search')),
              )),
      GoRoute(
          path: '/search',
          builder: (_, __) => const Scaffold(body: Text('Catálogo demo'))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('Buscar productos...'));
    await tester.pumpAndSettle();
    expect(router.canPop(), isTrue);
    expect(find.text('Catálogo demo'), findsOneWidget);
  });

  testWidgets('search can be disabled outside demo mode', (tester) async {
    await tester
        .pumpWidget(const MaterialApp(home: Scaffold(body: HomeSearchBar())));
    expect(tester.widget<InkWell>(find.byType(InkWell)).onTap, isNull);
  });
}
