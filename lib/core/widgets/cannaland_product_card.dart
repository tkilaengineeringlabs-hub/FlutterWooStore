import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../../features/products/domain/entities/product.dart';

/// Local visual demo state; this card never writes to favorites or checkout.
class CannalandProductCard extends StatefulWidget {
  const CannalandProductCard(
      {super.key,
      required this.product,
      this.rating = 4.8,
      this.isFeatured = false});
  final Product product;
  final double rating;
  final bool isFeatured;

  @override
  State<CannalandProductCard> createState() => _CannalandProductCardState();
}

class _CannalandProductCardState extends State<CannalandProductCard> {
  bool _favorite = false;
  bool _added = false;

  String _money(double? value) =>
      value == null || !value.isFinite ? '—' : '\$${value.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final price = double.tryParse(product.price);
    final previous = double.tryParse(product.regularPrice);
    final discounted = price != null &&
        previous != null &&
        price >= 0 &&
        previous > price &&
        previous.isFinite;
    final discount =
        discounted ? ((1 - price / previous) * 100).round().clamp(1, 99) : null;
    final rating = widget.rating.isFinite ? widget.rating.clamp(0.0, 5.0) : 0.0;
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final image = product.imageUrls.isEmpty ? '' : product.imageUrls.first;
    return Material(
      color: AppColors.background,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border, width: 0.8)),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(builder: (context, constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: constraints.maxWidth * 0.62,
              child: Stack(fit: StackFit.expand, children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 2),
                  child: image.startsWith('assets/')
                      ? Image.asset(image,
                          fit: BoxFit.contain,
                          semanticLabel: product.name,
                          errorBuilder: (_, __, ___) => const Icon(
                              Icons.image_not_supported_outlined,
                              color: AppColors.textSecondary))
                      : const Icon(Icons.image_not_supported_outlined,
                          color: AppColors.textSecondary),
                ),
                if (discount != null)
                  Positioned(
                      top: 8,
                      left: 8,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                            color: AppColors.promotionDiscount,
                            borderRadius: BorderRadius.circular(20)),
                        child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            child: Text('-$discount%',
                                style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700))),
                      )),
                if (widget.isFeatured)
                  Positioned(
                    top: discount != null ? 13 + 20 * scale : 8,
                    left: 8,
                    right: 8,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                              color: AppColors.featuredBadge,
                              borderRadius: BorderRadius.circular(20)),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            child: Text('DESTACADO',
                                style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 10,
                                    height: 1.1,
                                    fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton(
                      tooltip: _favorite
                          ? 'Quitar favorito demo'
                          : 'Marcar favorito demo',
                      isSelected: _favorite,
                      onPressed: () => setState(() => _favorite = !_favorite),
                      constraints:
                          const BoxConstraints.tightFor(width: 36, height: 36),
                      padding: EdgeInsets.zero,
                      icon: Icon(
                          _favorite ? Icons.favorite : Icons.favorite_border,
                          size: 20,
                          color: _favorite
                              ? AppColors.primary
                              : AppColors.textPrimary),
                    )),
              ]),
            ),
            Expanded(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 2, 10, 8),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                        height: 29 * scale,
                        child: Text(product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 12,
                                height: 1.2,
                                fontWeight: FontWeight.w600))),
                    const SizedBox(height: 2),
                    const Text('Producto de demostración',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 9,
                            height: 1.2)),
                    const SizedBox(height: 3),
                    Semantics(
                      label:
                          'Valoración demo ${rating.toStringAsFixed(1)} de 5',
                      excludeSemantics: true,
                      child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            ...List.generate(
                                5,
                                (index) => Icon(
                                    rating >= index + 1
                                        ? Icons.star
                                        : rating > index
                                            ? Icons.star_half
                                            : Icons.star_border,
                                    color: AppColors.productRating,
                                    size: 11)),
                            const SizedBox(width: 4),
                            Text(rating.toStringAsFixed(1),
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10,
                                    height: 1.2)),
                          ])),
                    ),
                    const Spacer(),
                    Row(children: [
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            if (discounted)
                              FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(_money(previous),
                                      style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 11,
                                          height: 1.1,
                                          decoration:
                                              TextDecoration.lineThrough))),
                            FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(_money(price),
                                    style: const TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 16,
                                        height: 1.2,
                                        fontWeight: FontWeight.w800))),
                          ])),
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: _added
                            ? 'Quitar selección demo'
                            : 'Añadir a selección demo',
                        onPressed: () => setState(() => _added = !_added),
                        style: IconButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor:
                                AppColors.categorySelectedForeground,
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(28, 28),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: const CircleBorder()),
                        constraints: const BoxConstraints.tightFor(
                            width: 28, height: 28),
                        icon: Icon(_added ? Icons.check : Icons.add, size: 20),
                      ),
                    ]),
                  ]),
            )),
          ],
        );
      }),
    );
  }
}
