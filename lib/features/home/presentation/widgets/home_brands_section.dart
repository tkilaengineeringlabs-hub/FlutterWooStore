import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'home_section_heading.dart';

class HomeBrandsSection extends StatefulWidget {
  const HomeBrandsSection({super.key});

  @override
  State<HomeBrandsSection> createState() => _HomeBrandsSectionState();
}

class _HomeBrandsSectionState extends State<HomeBrandsSection> {
  static const _brands = [
    ('Verde Vivo', Icons.eco_outlined, AppColors.primary),
    ('Nativa', Icons.water_drop_outlined, AppColors.textPrimary),
    ('CannaCraft', Icons.spa_outlined, AppColors.primary),
    ('Botánica', Icons.local_florist_outlined, AppColors.textPrimary),
    ('Monte Claro', Icons.park_outlined, AppColors.primary),
    ('Flora Lab', Icons.filter_vintage_outlined, AppColors.textPrimary),
  ];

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
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(13, 0, 0, 18),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.only(right: 13),
            child: HomeSectionHeading(
              title: 'Marcas destacadas',
              actionLabel: 'Ver todas',
              onPressed: _showAll,
            ),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(builder: (context, constraints) {
            const gap = 8.0;
            final width = (constraints.maxWidth - gap * 4) / 5;
            return SizedBox(
              height: 52,
              child: ListView.separated(
                controller: _controller,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(right: 13),
                itemCount: _brands.length,
                separatorBuilder: (_, __) => const SizedBox(width: gap),
                itemBuilder: (context, index) {
                  final (name, logo, color) = _brands[index];
                  return SizedBox(
                    width: width,
                    child: Semantics(
                      label: 'Logotipo ficticio de $name',
                      image: true,
                      child: Tooltip(
                        message: name,
                        child: ExcludeSemantics(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Center(
                              child: Icon(logo, color: color, size: 25),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ]),
      );
}
