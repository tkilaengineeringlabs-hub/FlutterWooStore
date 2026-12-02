import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Home search entry. Voice and filters remain explicit visual placeholders.
class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({super.key, this.onSearchTap});

  final VoidCallback? onSearchTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(13, 0, 13, 10),
      child: SizedBox(
        height: 36,
        child: Row(
          children: [
            Expanded(
              child: Material(
                color: AppColors.surface,
                shape: const StadiumBorder(
                  side: BorderSide(color: AppColors.border, width: 0.8),
                ),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: onSearchTap,
                        child: Semantics(
                          button: true,
                          enabled: onSearchTap != null,
                          label: 'Buscar productos en el catálogo demo',
                          excludeSemantics: true,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 14, right: 4),
                            child: SizedBox(
                              height: 36,
                              child: Row(children: [
                                const Icon(Icons.search,
                                    size: 21, color: AppColors.iconPrimary),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Buscar productos...',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: AppColors.textPrimary,
                                          fontSize: 13,
                                        ),
                                  ),
                                ),
                              ]),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const _UnavailableControl(
                      label: 'Búsqueda por voz no disponible',
                      icon: Icons.mic_none_outlined,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Material(
              color: AppColors.surface,
              shape: CircleBorder(
                  side: BorderSide(color: AppColors.border, width: 0.8)),
              child: _UnavailableControl(
                  label: 'Filtros no disponibles', icon: Icons.tune),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnavailableControl extends StatelessWidget {
  const _UnavailableControl({required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      enabled: false,
      child: Tooltip(
        message: label,
        child: SizedBox.square(
          dimension: 36,
          child: Icon(icon, color: AppColors.iconPrimary, size: 21),
        ),
      ),
    );
  }
}
