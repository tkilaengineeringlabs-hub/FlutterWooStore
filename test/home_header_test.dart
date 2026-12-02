import 'package:ecommerce_app/core/theme/app_colors.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/core/theme/theme_cubit.dart';
import 'package:ecommerce_app/features/home/presentation/widgets/home_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dark default and theme palette', () async {
    final cubit = ThemeCubit();
    expect(cubit.state, ThemeMode.dark);
    cubit.toggleTheme(false);
    expect(cubit.state, ThemeMode.light);
    cubit.toggleTheme(true);
    expect(cubit.state, ThemeMode.dark);
    expect(AppTheme.darkTheme.scaffoldBackgroundColor, const Color(0xFF030A04));
    expect(AppTheme.darkTheme.colorScheme.primary, const Color(0xFF39EF00));
    expect(AppTheme.darkTheme.colorScheme.surface, AppColors.surface);
    expect(AppTheme.darkTheme.colorScheme.outline, AppColors.border);
    expect(AppTheme.darkTheme.colorScheme.onSurfaceVariant,
        AppColors.textSecondary);
    expect(AppTheme.darkTheme.colorScheme.surfaceContainer, AppColors.surface);
    await cubit.close();
  });

  for (final width in [360.0, 390.0, 430.0]) {
    testWidgets('header layout, safe area and actions at $width dp',
        (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var bagTaps = 0;
      var notificationTaps = 0;
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.darkTheme,
        home: MediaQuery(
          data: MediaQueryData(
              size: Size(width, 800), padding: const EdgeInsets.only(top: 24)),
          child: Scaffold(
            drawer: const Drawer(child: Text('Menú demo')),
            appBar: HomeHeader(
                onBagPressed: () => bagTaps++,
                onNotificationsPressed: () => notificationTaps++),
          ),
        ),
      ));
      expect(tester.takeException(), isNull);
      final logo = tester.getRect(find.byType(FittedBox));
      expect(logo.center.dx, closeTo(width / 2, 0.1));
      expect(tester.getTopLeft(find.byType(HeaderCircleButton).first).dy,
          greaterThanOrEqualTo(24));
      final bag = tester.getRect(find.byTooltip('Abrir bolsa'));
      final menu = tester.getRect(find.byTooltip('Abrir menú'));
      expect(logo.right, lessThan(bag.left));
      expect(logo.left, greaterThan(menu.right));
      await tester.tap(find.byTooltip('Abrir bolsa'));
      await tester.tap(find.byTooltip('Notificaciones'));
      expect(bagTaps, 1);
      expect(notificationTaps, 1);
      await tester.tap(find.byTooltip('Abrir menú'));
      await tester.pumpAndSettle();
      expect(find.text('Menú demo'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
