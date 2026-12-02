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
    ('VERDE VIVO', 'VV'),
    ('NATIVA', 'N'),
    ('CANNACRAFT', 'CC'),
    ('BOTÁNICA', 'B'),
    ('MONTE CLARO', 'MC'),
    ('FLORA LAB', 'FL'),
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
            final width = (constraints.maxWidth - gap * 3) / 4;
            return SizedBox(
              height: 68,
              child: ListView.separated(
                controller: _controller,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(right: 13),
                itemCount: _brands.length,
                separatorBuilder: (_, __) => const SizedBox(width: gap),
                itemBuilder: (context, index) {
                  final (name, mark) = _brands[index];
                  return SizedBox(
                    width: width,
                    child: Semantics(
                      label: 'Marca de demostración $name',
                      child: ExcludeSemantics(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(mark,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 17,
                                    height: 1,
                                    fontWeight: FontWeight.w800,
                                  )),
                              const SizedBox(height: 4),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(name,
                                      maxLines: 1,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 8,
                                        fontWeight: FontWeight.w600,
                                      )),
                                ),
                              ),
                            ],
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
