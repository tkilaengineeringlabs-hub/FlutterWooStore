import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ecommerce_app/core/widgets/bottom_navigation.dart';
import 'package:ecommerce_app/features/cart/presentation/bloc/cart_bloc.dart';
import '../widgets/home_category_section.dart';
import 'package:go_router/go_router.dart';
import '../widgets/home_promotions_section.dart';
import '../widgets/home_featured_products_section.dart';
import '../widgets/home_new_arrivals_section.dart';
import '../widgets/home_best_sellers_section.dart';
import '../widgets/home_brands_section.dart';
import '../widgets/home_help_section.dart';
import '../bloc/best_sellers_bloc.dart';
import '../bloc/new_arrivals_bloc.dart';
import '../widgets/home_banner_carousel.dart';
import '../../../../features/categories/presentation/bloc/category_bloc.dart';
import '../widgets/home_secondary_banners.dart';
import '../widgets/home_header.dart';
import '../widgets/home_search_bar.dart';
import '../../../../core/config/app_config.dart';
import '../widgets/app_drawer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final BottomNavigation _bottomNavigation;

  @override
  void initState() {
    super.initState();
    _bottomNavigation = BottomNavigation();
    context.read<CartBloc>().add(LoadCart());
    if (AppConfig.demoMode &&
        context.read<BestSellersBloc>().state is BestSellersInitial) {
      context.read<BestSellersBloc>().add(LoadBestSellers());
    }
    if (AppConfig.demoMode &&
        context.read<NewArrivalsBloc>().state is NewArrivalsInitial) {
      context.read<NewArrivalsBloc>().add(LoadNewArrivals());
    }
    if (AppConfig.demoMode &&
        context.read<CategoryBloc>().state is CategoryInitial) {
      context.read<CategoryBloc>().add(LoadCategories());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: HomeHeader(
        onBagPressed: () => context.push('/cart'),
        onNotificationsPressed: () =>
            ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No tienes notificaciones nuevas.')),
        ),
      ),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HomeSearchBar(
              onSearchTap:
                  AppConfig.demoMode ? () => context.push('/search') : null,
            ),
            const HomeBannerCarousel(),
            BlocBuilder<CategoryBloc, CategoryState>(
              builder: (context, state) {
                final loaded = state is CategoriesLoaded ? state : null;
                return HomeCategorySection(
                  categories: AppConfig.demoMode
                      ? loaded?.categories ?? const []
                      : const [],
                  selectedCategory: loaded?.selectedCategory,
                  onSelected: AppConfig.demoMode && loaded != null
                      ? (category) => context
                          .read<CategoryBloc>()
                          .add(SelectCategory(category))
                      : null,
                  onViewAll: AppConfig.demoMode
                      ? () => context.push('/categories/all')
                      : null,
                );
              },
            ),
            BlocBuilder<BestSellersBloc, BestSellersState>(
              builder: (context, state) {
                if (!AppConfig.demoMode) return const SizedBox.shrink();
                if (state is BestSellersLoaded) {
                  return HomePromotionsSection(products: state.products);
                }
                if (state is BestSellersError) {
                  return Padding(
                    padding: const EdgeInsets.all(13),
                    child: Column(children: [
                      const Text('No se pudieron cargar las promociones demo.'),
                      TextButton(
                          onPressed: () => context
                              .read<BestSellersBloc>()
                              .add(LoadBestSellers()),
                          child: const Text('Reintentar')),
                    ]),
                  );
                }
                return const Padding(
                    padding: EdgeInsets.all(13),
                    child: LinearProgressIndicator(
                        semanticsLabel: 'Cargando promociones demo'));
              },
            ),
            const HomeSecondaryBanners(),
            BlocBuilder<NewArrivalsBloc, NewArrivalsState>(
              builder: (context, state) {
                if (!AppConfig.demoMode) return const SizedBox.shrink();
                if (state is NewArrivalsLoaded) {
                  return HomeFeaturedProductsSection(products: state.products);
                }
                if (state is NewArrivalsError) {
                  return Padding(
                    padding: const EdgeInsets.all(13),
                    child: Column(children: [
                      const Text('No se pudieron cargar los destacados demo.'),
                      TextButton(
                          onPressed: () => context
                              .read<NewArrivalsBloc>()
                              .add(LoadNewArrivals()),
                          child: const Text('Reintentar')),
                    ]),
                  );
                }
                return const Padding(
                    padding: EdgeInsets.all(13),
                    child: LinearProgressIndicator(
                        semanticsLabel: 'Cargando destacados demo'));
              },
            ),
            BlocBuilder<NewArrivalsBloc, NewArrivalsState>(
              builder: (context, state) {
                if (!AppConfig.demoMode || state is! NewArrivalsLoaded) {
                  return const SizedBox.shrink();
                }
                return HomeNewArrivalsSection(products: state.products);
              },
            ),
            BlocBuilder<BestSellersBloc, BestSellersState>(
              builder: (context, state) {
                if (!AppConfig.demoMode || state is! BestSellersLoaded) {
                  return const SizedBox.shrink();
                }
                return HomeBestSellersSection(products: state.products);
              },
            ),
            const HomeBrandsSection(),
            const HomeHelpSection(),
            const SizedBox(height: 8),
          ],
        ),
      ),
      bottomNavigationBar: _bottomNavigation,
    );
  }
}
