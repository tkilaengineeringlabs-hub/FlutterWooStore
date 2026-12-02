import 'package:flutter/material.dart';

import '../../../../core/widgets/cannaland_product_card.dart';
import '../../../products/domain/entities/product.dart';
import 'home_section_heading.dart';

class HomeBestSellersSection extends StatefulWidget {
  const HomeBestSellersSection({super.key, required this.products});

  final List<Product> products;

  @override
  State<HomeBestSellersSection> createState() => _HomeBestSellersSectionState();
}

class _HomeBestSellersSectionState extends State<HomeBestSellersSection> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showAll() {
    if (!_controller.hasClients) return;
    _controller.animateTo(
      _controller.position.maxScrollExtent,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.products.isEmpty) return const SizedBox.shrink();
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    return Padding(
      padding: const EdgeInsets.fromLTRB(13, 0, 0, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(right: 13),
          child: HomeSectionHeading(
            title: 'Más vendidos',
            actionLabel: 'Ver todas',
            onPressed: _showAll,
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(builder: (context, constraints) {
          final cardWidth = (constraints.maxWidth * .49).clamp(150.0, 170.0);
          final cardHeight = cardWidth * .62 + 110 * scale;
          return SizedBox(
            height: cardHeight,
            child: ListView.separated(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: 13),
              itemCount: widget.products.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) => SizedBox(
                width: cardWidth,
                child: CannalandProductCard(
                  key: ValueKey('best-${widget.products[index].id}'),
                  product: widget.products[index],
                  rating: index.isEven ? 4.9 : 4.7,
                ),
              ),
            ),
          );
        }),
      ]),
    );
  }
}
