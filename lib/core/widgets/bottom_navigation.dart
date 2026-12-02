import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';

class BottomNavigation extends StatelessWidget {
  BottomNavigation({super.key});

  // Preserved for the existing demo cart animations.
  final GlobalKey cartIconKey = GlobalKey();
  static const _items = [
    (label: 'Inicio', route: '/home', icon: Icons.home_outlined),
    (
      label: 'Categorías',
      route: '/categories/all',
      icon: Icons.grid_view_outlined
    ),
    (label: 'Favoritos', route: '/wishlist', icon: Icons.favorite_border),
    (label: 'Carrito', route: '/cart', icon: Icons.shopping_cart_outlined),
    (label: 'Cuenta', route: '/profile', icon: Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return Material(
      color: AppColors.background,
      child: DecoratedBox(
        decoration: const BoxDecoration(
            border:
                Border(top: BorderSide(color: AppColors.border, width: 0.8))),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64 + 10 * (scale.clamp(1.0, 2.0) - 1),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Row(
                  children: List.generate(_items.length, (index) {
                final item = _items[index];
                final selected = location == item.route ||
                    (index == 1 &&
                        (location == '/products' ||
                            location.startsWith('/category/')));
                final color =
                    selected ? AppColors.primary : AppColors.textPrimary;
                return Expanded(
                  child: Semantics(
                    label: item.label,
                    button: true,
                    selected: selected,
                    excludeSemantics: true,
                    child: InkWell(
                      key: ValueKey('bottom-nav-${item.label}'),
                      onTap: () {
                        if (!selected || location != item.route) {
                          context.go(item.route);
                        }
                      },
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                                selected && index == 0 ? Icons.home : item.icon,
                                key: index == 3 ? cartIconKey : null,
                                size: 24,
                                color: color),
                            const SizedBox(height: 3),
                            FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(item.label,
                                    maxLines: 1,
                                    style: TextStyle(
                                        color: color,
                                        fontSize: 10,
                                        fontWeight: selected
                                            ? FontWeight.w600
                                            : FontWeight.w400))),
                          ]),
                    ),
                  ),
                );
              })),
            ),
          ),
        ),
      ),
    );
  }
}
