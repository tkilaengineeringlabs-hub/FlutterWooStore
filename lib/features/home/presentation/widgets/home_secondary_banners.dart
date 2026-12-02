import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';

/// Informational demo artwork. No shipping or commercial service is invoked.
class HomeSecondaryBanners extends StatelessWidget {
  const HomeSecondaryBanners({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(13, 0, 13, 16),
      child: Column(children: [
        SecondaryBanner(
          key: const ValueKey('home-coverage-banner'),
          designSize: const Size(700, 175),
          assetPath: 'assets/banners/cannaland_coverage_demo.svg',
          semanticLabel:
              'Cobertura de demostración. Zonas ilustrativas, sin envíos reales. Solo información.',
          child: Stack(children: [
            const Positioned(
                left: 350,
                top: 24,
                child: Text('CONOCE NUESTRA\nCOBERTURA DEMO',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 23,
                        height: 1.05,
                        fontWeight: FontWeight.w800))),
            const Positioned(
                left: 350,
                top: 83,
                child: Text('ZONAS ILUSTRATIVAS',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 17,
                        fontWeight: FontWeight.w600))),
            Positioned(
                left: 350,
                top: 117,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                      border: Border.all(color: AppColors.textSecondary),
                      borderRadius: BorderRadius.circular(20)),
                  child: const Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                      child: Text('Solo información · sin envíos reales',
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                              color: AppColors.textPrimary, fontSize: 11))),
                )),
          ]),
        ),
        const SizedBox(height: 12),
        const SecondaryBanner(
          key: ValueKey('home-outlet-banner'),
          designSize: Size(700, 165),
          assetPath: 'assets/banners/cannaland_outlet_demo.svg',
          semanticLabel:
              'Outlet de demostración. Papelería, bolsas reutilizables y termos. Colección ficticia, sin venta real.',
          child: Stack(children: [
            Positioned(
                left: 44,
                top: 6,
                child: Text.rich(
                    TextSpan(text: 'OUT', children: [
                      TextSpan(
                          text: 'LET',
                          style: TextStyle(color: AppColors.primary))
                    ]),
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 63,
                        height: 1.05,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -2))),
            Positioned(
                left: 365,
                top: 16,
                child: Text('HALLAZGOS DE\nTEMPORADA',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 21,
                        height: 1.02,
                        fontWeight: FontWeight.w800))),
            Positioned(
                left: 365,
                top: 63,
                child: Text('Colección demo · sin venta real',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600))),
          ]),
        ),
      ]),
    );
  }
}

/// Scales local vector artwork and native text as one proportionate composition.
/// It is informational by design and exposes no misleading tap action.
class SecondaryBanner extends StatelessWidget {
  const SecondaryBanner(
      {super.key,
      required this.designSize,
      required this.assetPath,
      required this.semanticLabel,
      required this.child});
  final Size designSize;
  final String assetPath;
  final String semanticLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: designSize.aspectRatio,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: AppColors.border, width: 0.8)),
          child: Stack(fit: StackFit.expand, children: [
            SvgPicture.asset(assetPath,
                fit: BoxFit.contain, excludeFromSemantics: true),
            FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                    width: designSize.width,
                    height: designSize.height,
                    child: child)),
          ]),
        ),
      ),
    );
  }
}
