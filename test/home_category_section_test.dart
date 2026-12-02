import 'package:dartz/dartz.dart';
import 'package:ecommerce_app/core/error/failures.dart';
import 'package:ecommerce_app/core/theme/app_colors.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/features/categories/domain/entities/category.dart';
import 'package:ecommerce_app/features/categories/domain/repositories/category_repository.dart';
import 'package:ecommerce_app/features/categories/presentation/bloc/category_bloc.dart';
import 'package:ecommerce_app/features/home/presentation/widgets/home_category_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _DemoCategoryRepository implements CategoryRepository {
  @override
  Future<Either<Failure, List<Category>>> getCategories() async => const Right([
        Category(id: 33, name: 'Best Sellers', slug: 'demo-33'),
        Category(id: 29, name: 'New Arrivals', slug: 'demo-29'),
        Category(id: 40, name: 'Accessories', slug: 'demo-40'),
      ]);
}

Material chip(WidgetTester tester, String id) =>
    tester.widget<Material>(find.byKey(ValueKey('home-category-$id')));

void main() {
  for (final width in [360.0, 390.0, 430.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets(
          'categories select and scroll at $width dp, text scale $scale',
          (tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final bloc = CategoryBloc(repository: _DemoCategoryRepository())
          ..add(LoadCategories());
        addTearDown(bloc.close);
        var viewAllTaps = 0;
        await tester.pumpWidget(MaterialApp(
          theme: AppTheme.darkTheme,
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Scaffold(
              body: BlocProvider.value(
                value: bloc,
                child: BlocBuilder<CategoryBloc, CategoryState>(
                    builder: (context, state) {
                  if (state is! CategoriesLoaded) {
                    return const SizedBox.shrink();
                  }
                  return HomeCategorySection(
                    categories: state.categories,
                    selectedCategory: state.selectedCategory,
                    onSelected: (category) =>
                        bloc.add(SelectCategory(category)),
                    onViewAll: () => viewAllTaps++,
                  );
                }),
              ),
            ),
          ),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Categorías'), findsOneWidget);
        expect(tester.getTopLeft(find.text('Categorías')).dx, 13);
        expect(
            tester
                .getTopLeft(find.byKey(const ValueKey('home-category-all')))
                .dx,
            13);
        if (scale == 1) {
          expect(
              tester
                  .getSize(find.byKey(const ValueKey('home-category-all')))
                  .height,
              30);
        }
        expect(chip(tester, 'all').color, AppColors.primary);
        expect((bloc.state as CategoriesLoaded).selectedCategory, isNull);
        await tester.tap(find.text('Más vendidos'));
        await tester.pumpAndSettle();
        expect((bloc.state as CategoriesLoaded).selectedCategory?.id, 33);
        expect(chip(tester, '33').color, AppColors.primary);
        expect(chip(tester, 'all').color, AppColors.surface);
        expect((chip(tester, 'all').shape as StadiumBorder).side.color,
            AppColors.border);
        await tester.tap(find.text('Todas'));
        await tester.pumpAndSettle();
        expect((bloc.state as CategoriesLoaded).selectedCategory, isNull);
        expect(chip(tester, 'all').color, AppColors.primary);
        await tester.drag(find.byKey(const ValueKey('home-category-list')),
            const Offset(-700, 0));
        await tester.pumpAndSettle();
        expect(find.text('Accesorios').hitTestable(), findsOneWidget);
        await tester.tap(find.text('Accesorios'));
        await tester.pumpAndSettle();
        expect((bloc.state as CategoriesLoaded).selectedCategory?.id, 40);
        expect(chip(tester, '40').color, AppColors.primary);
        final last =
            tester.getRect(find.byKey(const ValueKey('home-category-40')));
        expect(last.right, closeTo(width - 13, 0.1));
        await tester.tap(find.text('Ver todas'));
        expect(viewAllTaps, 1);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
