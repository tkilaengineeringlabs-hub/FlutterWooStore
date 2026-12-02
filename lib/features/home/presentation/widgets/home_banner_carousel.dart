import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';

/// Local demonstration content; these promotions have no commercial actions.
class HomeBannerCarousel extends StatefulWidget {
  const HomeBannerCarousel({super.key});

  @override
  State<HomeBannerCarousel> createState() => _HomeBannerCarouselState();
}

class _HomeBannerCarouselState extends State<HomeBannerCarousel> {
  int _activeIndex = 0;

  static const _banners = [
    (
      title: 'DALE COLOR\nA TUS IDEAS',
      subtitle: 'Cuadernos y papelería',
      offer: '20% EN TU KIT CREATIVO',
      image: 'assets/sliders/cannaland_demo_1.svg'
    ),
    (
      title: 'LLEVA CONTIGO\nLO QUE IMPORTA',
      subtitle: 'Bolsas reutilizables',
      offer: 'TU NUEVO BÁSICO',
      image: 'assets/sliders/cannaland_demo_2.svg'
    ),
    (
      title: 'TU RITMO,\nTU MOMENTO',
      subtitle: 'Termos para cada día',
      offer: 'DESCUBRE LA COLECCIÓN',
      image: 'assets/sliders/cannaland_demo_3.svg'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(13, 2, 13, 12),
      child: Column(
        children: [
          ClipRRect(
            key: const ValueKey('home-banner-viewport'),
            borderRadius: BorderRadius.circular(14),
            child: CarouselSlider.builder(
              itemCount: _banners.length,
              options: CarouselOptions(
                aspectRatio: 3.65,
                viewportFraction: 1,
                autoPlay: true,
                autoPlayInterval: const Duration(seconds: 5),
                autoPlayAnimationDuration: const Duration(milliseconds: 500),
                autoPlayCurve: Curves.easeInOut,
                onPageChanged: (index, reason) =>
                    setState(() => _activeIndex = index),
              ),
              itemBuilder: (context, index, realIndex) {
                final banner = _banners[index];
                return Semantics(
                  image: true,
                  label: 'Demostración: ${banner.subtitle}. ${banner.offer}.',
                  excludeSemantics: true,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      SvgPicture.asset(banner.image, fit: BoxFit.cover),
                      FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: 730,
                          height: 200,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(26, 16, 260, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('CANNALAND · DEMO',
                                    textScaler: TextScaler.noScaling,
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 2)),
                                const Spacer(),
                                Text(banner.title,
                                    textScaler: TextScaler.noScaling,
                                    style: const TextStyle(
                                        fontSize: 30,
                                        height: 1.02,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary)),
                                const SizedBox(height: 4),
                                Text(banner.subtitle,
                                    textScaler: TextScaler.noScaling,
                                    style: const TextStyle(
                                        fontSize: 15,
                                        color: AppColors.textPrimary)),
                                const Spacer(),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(30)),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 5),
                                    child: Text(banner.offer,
                                        textScaler: TextScaler.noScaling,
                                        style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.background)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_banners.length, (index) {
              final active = index == _activeIndex;
              return Padding(
                padding: EdgeInsets.only(left: index == 0 ? 0 : 5),
                child: Semantics(
                  label: 'Banner ${index + 1} de ${_banners.length}',
                  selected: active,
                  child: AnimatedContainer(
                    key: ValueKey('home-banner-indicator-$index'),
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    width: active ? 33 : 21,
                    height: 7,
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.primary
                          : AppColors.carouselIndicatorInactive,
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
