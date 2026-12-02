import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cannaland_product_card.dart';
import '../../../products/domain/entities/product.dart';
import 'home_section_heading.dart';

class HomeNewArrivalsSection extends StatefulWidget {
  const HomeNewArrivalsSection({super.key, required this.products});

  final List<Product> products;

  @override
  State<HomeNewArrivalsSection> createState() => _HomeNewArrivalsSectionState();
}

class _HomeNewArrivalsSectionState extends State<HomeNewArrivalsSection> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    if (widget.products.isEmpty) return const SizedBox.shrink();
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    return Padding(
      padding: const EdgeInsets.fromLTRB(13, 0, 13, 16),
      child: Column(children: [
        HomeSectionHeading(
          title: 'Novedades',
          actionLabel: _showAll ? 'Ver menos' : 'Ver todas',
          onPressed: () => setState(() => _showAll = !_showAll),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(builder: (context, constraints) {
          final width = (constraints.maxWidth - 10) / 2;
          final products = widget.products
              .take(_showAll ? widget.products.length : 2)
              .toList();
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              mainAxisExtent: width * 0.62 + 110 * scale,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) => Stack(
              children: [
                Positioned.fill(
                  child: CannalandProductCard(
                    key: ValueKey('new-${products[index].id}'),
                    product: products[index],
                    rating: index.isEven ? 4.8 : 4.7,
                  ),
                ),
                Positioned(
                  top: 42,
                  left: 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Text(
                        'NUEVO',
                        style: TextStyle(
                          color: AppColors.categorySelectedForeground,
                          fontSize: 9,
                          height: 1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ]),
    );
  }
}
