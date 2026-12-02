import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';

/// Native, responsive header. The wordmark is temporary until brand assets exist.
class HomeHeader extends StatelessWidget implements PreferredSizeWidget {
  const HomeHeader({
    super.key,
    required this.onBagPressed,
    required this.onNotificationsPressed,
  });

  final VoidCallback onBagPressed;
  final VoidCallback onNotificationsPressed;

  @override
  Size get preferredSize => const Size.fromHeight(48);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Material(
        color: AppColors.background,
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: preferredSize.height,
            child: LayoutBuilder(builder: (context, constraints) {
              final inset = (constraints.maxWidth * 0.033 - 2).clamp(8.0, 13.0);
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: inset),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Center(
                      child: SizedBox(
                        width: constraints.maxWidth * 0.29,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Semantics(
                            label: 'CANNALAND, logotipo temporal',
                            child: Text.rich(
                              const TextSpan(text: 'CANNA', children: [
                                TextSpan(
                                    text: 'LAND',
                                    style: TextStyle(color: AppColors.primary)),
                              ]),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.8,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: HeaderCircleButton(
                        label: 'Abrir menú',
                        icon: Icons.menu,
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        HeaderCircleButton(
                            label: 'Abrir bolsa',
                            icon: Icons.shopping_bag_outlined,
                            onPressed: onBagPressed),
                        HeaderCircleButton(
                            label: 'Notificaciones',
                            icon: Icons.notifications_none_outlined,
                            showIndicator: true,
                            onPressed: onNotificationsPressed),
                      ]),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class HeaderCircleButton extends StatelessWidget {
  const HeaderCircleButton(
      {super.key,
      required this.label,
      required this.icon,
      required this.onPressed,
      this.showIndicator = false});
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool showIndicator;

  @override
  Widget build(BuildContext context) {
    // Extra vertical touch space preserves the compact reference composition.
    return SizedBox(
      width: 36,
      height: 48,
      child: Stack(alignment: Alignment.center, children: [
        Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border, width: 0.8))),
        IconButton(
            constraints: const BoxConstraints.tightFor(width: 36, height: 48),
            padding: EdgeInsets.zero,
            tooltip: label,
            onPressed: onPressed,
            icon: Icon(icon, size: 21, color: AppColors.iconPrimary)),
        if (showIndicator)
          Positioned(
              top: 8,
              right: 2,
              child: IgnorePointer(
                  child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                          color: AppColors.primary, shape: BoxShape.circle)))),
      ]),
    );
  }
}
