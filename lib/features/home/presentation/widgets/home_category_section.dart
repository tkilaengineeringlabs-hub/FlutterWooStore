import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../categories/domain/entities/category.dart';

/// Controlled category selector; data and selection stay in the existing BLoC.
class HomeCategorySection extends StatelessWidget {
  const HomeCategorySection({
    super.key,
    required this.categories,
    this.selectedCategory,
    this.onSelected,
    this.onViewAll,
  });

  final List<Category> categories;
  final Category? selectedCategory;
  final ValueChanged<Category?>? onSelected;
  final VoidCallback? onViewAll;

  String _label(Category category) => switch (category.name) {
        'Best Sellers' => 'Más vendidos',
        'New Arrivals' => 'Novedades',
        'Accessories' => 'Accesorios',
        _ => category.name,
      };

  IconData _icon(Category category) => switch (category.name) {
        'Best Sellers' => Icons.star_border_rounded,
        'New Arrivals' => Icons.new_releases_outlined,
        'Accessories' => Icons.headphones_outlined,
        _ => Icons.category_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final chipHeight = 30.0 * textScale.clamp(1.0, 2.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Categorías',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                TextButton(
                  onPressed: onViewAll,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    disabledForegroundColor: AppColors.textSecondary,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('Ver todas',
                        style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w600)),
                    SizedBox(width: 4),
                    Icon(Icons.chevron_right, size: 16),
                  ]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: chipHeight,
            child: ListView.separated(
              key: const ValueKey('home-category-list'),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 13),
              itemCount: categories.length + 1,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final category = index == 0 ? null : categories[index - 1];
                final selected = selectedCategory?.id == category?.id;
                final foreground = selected
                    ? AppColors.categorySelectedForeground
                    : AppColors.textPrimary;
                return Semantics(
                  button: true,
                  selected: selected,
                  child: Material(
                    key: ValueKey(category == null
                        ? 'home-category-all'
                        : 'home-category-${category.id}'),
                    color: selected ? AppColors.primary : AppColors.surface,
                    shape: StadiumBorder(
                        side: BorderSide(
                            color:
                                selected ? AppColors.primary : AppColors.border,
                            width: 0.8)),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onSelected == null
                          ? null
                          : () => onSelected!(category),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(
                              category == null
                                  ? Icons.grid_view_rounded
                                  : _icon(category),
                              size: 16,
                              color: foreground),
                          const SizedBox(width: 8),
                          Text(
                            category == null ? 'Todas' : _label(category),
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                    color: foreground,
                                    fontSize: 11,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w500),
                          ),
                        ]),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
