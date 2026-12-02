import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cannaland_product_card.dart';
import '../../../products/domain/entities/product.dart';

/// Expands only the locally supplied demo featured products; no network navigation.
class HomeFeaturedProductsSection extends StatefulWidget {
  const HomeFeaturedProductsSection({super.key, required this.products});
  final List<Product> products;

  @override
  State<HomeFeaturedProductsSection> createState() =>
      _HomeFeaturedProductsSectionState();
}

class _HomeFeaturedProductsSectionState
    extends State<HomeFeaturedProductsSection> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    if (widget.products.isEmpty) return const SizedBox.shrink();
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    return Padding(
      padding: const EdgeInsets.fromLTRB(13, 0, 13, 16),
      child: Column(children: [
        Row(children: [
          Expanded(
              child: Text('Productos destacados',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700))),
          TextButton(
            onPressed: () => setState(() => _showAll = !_showAll),
            style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(_showAll ? 'Ver menos' : 'Ver todas',
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w600)),
              const SizedBox(width: 4),
              Icon(_showAll ? Icons.expand_less : Icons.chevron_right,
                  size: 16),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        LayoutBuilder(builder: (context, constraints) {
          final width = (constraints.maxWidth - 10) / 2;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: width * 0.62 + 110 * scale),
            itemCount: _showAll
                ? widget.products.length
                : widget.products.length.clamp(0, 2),
            itemBuilder: (context, index) => CannalandProductCard(
                key: ValueKey(widget.products[index].id),
                product: widget.products[index],
                rating: index.isEven ? 4.8 : 4.6,
                isFeatured: true),
          );
        }),
      ]),
    );
  }
}
