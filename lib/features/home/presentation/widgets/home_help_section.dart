import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class HomeHelpSection extends StatelessWidget {
  const HomeHelpSection({super.key});

  static const _items = [
    (
      Icons.support_agent_outlined,
      'Soporte',
      'Habla con nuestro equipo',
    ),
    (
      Icons.local_shipping_outlined,
      'Seguimiento de pedidos',
      'Consulta el estado de tu pedido',
    ),
    (
      Icons.help_outline,
      'Preguntas frecuentes',
      'Resuelve tus dudas',
    ),
  ];

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(13, 0, 13, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Centro de ayuda',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  )),
          const SizedBox(height: 10),
          ..._items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Semantics(
                  label: '${item.$2}. ${item.$3}. Información de demostración',
                  child: ExcludeSemantics(
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 58),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 13, vertical: 9),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(children: [
                        Icon(item.$1, color: AppColors.primary, size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(item.$2,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  )),
                              const SizedBox(height: 2),
                              Text(item.$3,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10,
                                  )),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right,
                            color: AppColors.textSecondary, size: 18),
                      ]),
                    ),
                  ),
                ),
              )),
        ]),
      );
}
