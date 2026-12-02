import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/demo/demo_images.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/fly_to_cart_animation.dart';
import '../../../../core/widgets/app_color_selector.dart';
import '../../../../core/widgets/app_product_attributes.dart';
import '../../../../core/widgets/cannaland_product_card.dart';
import '../../../browsing_history/domain/entities/browsing_history_item.dart';
import '../../../browsing_history/presentation/cubit/browsing_history_cubit.dart';
import '../../../cart/domain/entities/cart_item.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/widgets/cart_button.dart';
import '../../../favorites/presentation/widgets/favorite_button.dart';
import '../../domain/entities/product.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen>
    with TickerProviderStateMixin {
  final _scrollController = ScrollController();
  final _pageController = PageController();
  final _galleryKey = GlobalKey();
  final _cartIconKey = GlobalKey();
  final _addButtonKey = GlobalKey();
  final _stickyAddButtonKey = GlobalKey();
  final _scrollViewportKey = GlobalKey();
  late final TabController _tabController;
  Timer? _cartBounceTimer;

  int _imageIndex = 0;
  int _quantity = 1;
  int _selectedTab = 0;
  bool _showStickyCart = false;
  bool _isAdding = false;
  bool _cartBounce = false;
  bool _buttonPressed = false;
  bool _scheduledVisibilityCheck = false;
  String? _selectedColor;
  final Map<String, String> _selectedVariants = {};

  List<String> get _images => widget.product.imageUrls.isNotEmpty
      ? widget.product.imageUrls
      : const ['assets/images/headset.png'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(_onTabChanged);
    final colorOptions = _colors();
    if (colorOptions.isNotEmpty) _selectedColor = colorOptions.keys.first;
    final groups = <String, List<String>>{};
    for (final (label, value) in _variantSets) {
      groups.putIfAbsent(label, () => []).add(value);
    }
    for (final entry in groups.entries) {
      _selectedVariants[entry.key] = entry.value.first;
    }
    _scrollController.addListener(_scheduleVisibilityCheck);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recordLocalBrowsingHistory();
      _scheduleVisibilityCheck();
    });
  }

  @override
  void dispose() {
    _cartBounceTimer?.cancel();
    _scrollController
      ..removeListener(_scheduleVisibilityCheck)
      ..dispose();
    _pageController.dispose();
    _tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    super.dispose();
  }

  void _recordLocalBrowsingHistory() {
    if (!mounted) return;
    final product = widget.product;
    try {
      context.read<BrowsingHistoryCubit>().addProductToHistory(
            BrowsingHistoryItem(
              id: product.id,
              name: product.name,
              slug: product.slug,
              permalink: product.permalink,
              description: product.description,
              shortDescription: product.shortDescription,
              price: product.price,
              regularPrice: product.regularPrice,
              salePrice: product.salePrice,
              imageUrls: product.imageUrls,
              categories: product.categories,
              attributes: product.attributes,
              stockStatus: product.stockStatus,
              priceHtml: product.priceHtml,
              viewedAt: DateTime.now(),
            ),
          );
    } on FlutterError {
      // Browsing history is optional for isolated detail previews and tests.
    }
  }

  void _onTabChanged() {
    if (_tabController.index == _selectedTab) return;
    setState(() => _selectedTab = _tabController.index);
  }

  void _scheduleVisibilityCheck() {
    if (_scheduledVisibilityCheck) return;
    _scheduledVisibilityCheck = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduledVisibilityCheck = false;
      if (!mounted) return;
      final buttonContext = _addButtonKey.currentContext;
      final viewportContext = _scrollViewportKey.currentContext;
      if (buttonContext == null || viewportContext == null) return;
      final buttonBox = buttonContext.findRenderObject() as RenderBox?;
      final viewportBox = viewportContext.findRenderObject() as RenderBox?;
      if (buttonBox == null || viewportBox == null) return;
      final buttonTop = buttonBox.localToGlobal(Offset.zero).dy;
      final buttonBottom = buttonTop + buttonBox.size.height;
      final viewportTop = viewportBox.localToGlobal(Offset.zero).dy;
      final viewportBottom = viewportTop + viewportBox.size.height;
      final originalVisible =
          buttonTop >= viewportTop && buttonBottom <= viewportBottom;
      final nextShowSticky = !originalVisible;
      if (_showStickyCart != nextShowSticky) {
        setState(() => _showStickyCart = nextShowSticky);
      }
    });
  }

  Map<String, String> _colors() {
    for (final attribute in widget.product.attributes) {
      final parts = attribute.split(':');
      if (parts.length < 2 ||
          !{'color', 'colour', 'colorway'}
              .contains(parts.first.trim().toLowerCase())) {
        continue;
      }
      final colors = <String, String>{};
      for (final entry in parts.skip(1).join(':').split(',')) {
        final option = entry.trim();
        final hashIndex = option.indexOf('#');
        if (hashIndex > 0 && hashIndex + 1 < option.length) {
          colors[option.substring(0, hashIndex).trim()] =
              '#${option.substring(hashIndex + 1).trim()}';
        } else if (option.isNotEmpty) {
          colors[option] = '';
        }
      }
      return colors;
    }
    return const {};
  }

  List<(String, String)> get _variantSets {
    final variants = <(String, String)>[];
    const names = {
      'size': 'Tamaño',
      'talla': 'Tamaño',
      'variant': 'Variante',
      'variante': 'Variante',
      'model': 'Modelo',
      'modelo': 'Modelo',
      'presentation': 'Presentación',
      'presentacion': 'Presentación',
    };
    for (final attribute in widget.product.attributes) {
      final parts = attribute.split(':');
      if (parts.length < 2) continue;
      final key = parts.first.trim().toLowerCase();
      final label = names[key];
      if (label == null) continue;
      final values = parts.skip(1).join(':').split(',').map((e) => e.trim());
      for (final value in values) {
        if (value.isNotEmpty) variants.add((label, value));
      }
    }
    return variants;
  }

  Map<String, String> get _additionalAttributes {
    const ignored = {
      'size',
      'talla',
      'variant',
      'variante',
      'model',
      'modelo',
      'presentation',
      'presentacion',
      'color',
      'colour',
      'colorway',
    };
    final attributes = <String, String>{};
    for (final attribute in widget.product.attributes) {
      final parts = attribute.split(':');
      if (parts.length < 2) continue;
      final name = parts.first.trim();
      if (ignored.contains(name.toLowerCase())) continue;
      attributes[name] = parts.skip(1).join(':').trim();
    }
    return attributes;
  }

  int? get _discountPercent {
    final price = double.tryParse(widget.product.price);
    final regular = double.tryParse(widget.product.regularPrice);
    if (price == null || regular == null || regular <= price || price < 0) {
      return null;
    }
    return ((1 - price / regular) * 100).round().clamp(1, 99);
  }

  String _plainText(String value) => value
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  Future<void> _openImage() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppColors.background,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(children: [
          InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: AspectRatio(
              aspectRatio: 1,
              child: DemoImages.network(
                _images[_imageIndex],
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.image_not_supported_outlined,
                  color: AppColors.textSecondary,
                  size: 56,
                ),
              ),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: IconButton.filledTonal(
              onPressed: () => Navigator.of(dialogContext).pop(),
              icon: const Icon(Icons.close),
              tooltip: 'Cerrar imagen',
            ),
          ),
        ]),
      ),
    );
  }

  bool _isFullyVisible(GlobalKey key) {
    final targetContext = key.currentContext;
    final viewportContext = _scrollViewportKey.currentContext;
    if (targetContext == null || viewportContext == null) return false;
    final target = targetContext.findRenderObject() as RenderBox?;
    final viewport = viewportContext.findRenderObject() as RenderBox?;
    if (target == null || viewport == null) return false;
    final top = target.localToGlobal(Offset.zero).dy;
    final viewportTop = viewport.localToGlobal(Offset.zero).dy;
    final viewportBottom = viewportTop + viewport.size.height;
    return top >= viewportTop && top + target.size.height <= viewportBottom;
  }

  Future<void> _addToCart({required GlobalKey sourceButtonKey}) async {
    if (_isAdding) return;
    if (!AppConfig.demoMode) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Agregar al carrito está disponible en el catálogo demo.'),
      ));
      return;
    }
    setState(() {
      _isAdding = true;
      _buttonPressed = true;
    });
    HapticFeedback.lightImpact();
    if (!MediaQuery.of(context).disableAnimations) {
      Future<void>.delayed(const Duration(milliseconds: 130), () {
        if (mounted) setState(() => _buttonPressed = false);
      });
    }

    void confirm() {
      if (!mounted) return;
      final variantAttributes = {
        for (final entry in _selectedVariants.entries)
          if (entry.value.isNotEmpty) entry.key: entry.value,
      };
      final colors = _colors();
      final selectedColorCode = _selectedColor == null
          ? null
          : colors[_selectedColor!];
      final selectedSize = _selectedVariants['Tamaño'];
      final cartItem = CartItem(
        productId: widget.product.id,
        name: widget.product.name,
        imageUrl: widget.product.imageUrls.isNotEmpty
            ? widget.product.imageUrls.first
            : 'assets/images/headset.png',
        price: widget.product.price,
        quantity: _quantity,
        selectedColor: selectedColorCode?.isNotEmpty == true
            ? '$_selectedColor $selectedColorCode'
            : _selectedColor,
        selectedSize: selectedSize,
        additionalAttributes:
            variantAttributes.isEmpty ? null : variantAttributes,
      );
      context.read<CartBloc>().add(AddCartItem(cartItem));
      HapticFeedback.mediumImpact();
      setState(() {
        _isAdding = false;
        _buttonPressed = false;
        _cartBounce = true;
      });
      _cartBounceTimer?.cancel();
      _cartBounceTimer = Timer(const Duration(milliseconds: 220), () {
        if (mounted) setState(() => _cartBounce = false);
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.surface,
        content: Row(children: [
          const Icon(Icons.check_circle_outline,
              color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text('Agregado al carrito demo · Cantidad: $_quantity',
                style: const TextStyle(color: AppColors.textPrimary)),
          ),
        ]),
      ));
    }

    final sourceKey = _isFullyVisible(_galleryKey)
        ? _galleryKey
        : sourceButtonKey;
    if (MediaQuery.of(context).disableAnimations ||
        widget.product.imageUrls.isEmpty ||
        !_isFullyVisible(sourceKey) ||
        _cartIconKey.currentContext == null) {
      confirm();
      return;
    }
    FlyToCartAnimation.animate(
      context: context,
      imageKey: sourceKey,
      cartIconKey: _cartIconKey,
      product: widget.product,
      duration: const Duration(milliseconds: 650),
      curvedPath: true,
      centered: true,
      onComplete: confirm,
    );
  }

  void _shareDemoProduct() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Compartir no está habilitado en esta demostración.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final colors = _colors();
    final variants = _variantSets;
    final relatedProducts = AppConfig.demoMode ? _demoRelatedProducts : const <Product>[];
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        toolbarHeight: 64,
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        titleSpacing: 0,
        title: SizedBox(
          width: double.infinity,
          child: Stack(alignment: Alignment.center, children: [
          const Center(child: _CannalandWordmark(fontSize: 15)),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 13),
              child: _HeaderCircleButton(
                icon: Icons.arrow_back,
                tooltip: 'Regresar',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 5),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                _HeaderCircleButton(
                  icon: Icons.ios_share_outlined,
                  tooltip: 'Compartir',
                  onPressed: _shareDemoProduct,
                  size: 36,
                ),
                const SizedBox(width: 2),
                SizedBox(
                  width: 36,
                  height: 40,
                  child: FavoriteButton(
                    productId: widget.product.id,
                    name: widget.product.name,
                    imageUrl: widget.product.imageUrls.isEmpty
                        ? ''
                        : widget.product.imageUrls.first,
                    price: widget.product.price,
                    iconColor: AppColors.textPrimary,
                    tooltip: 'Favorito demo',
                    showSnackbar: false,
                  ),
                ),
                SizedBox(
                  width: 36,
                  height: 40,
                  child: AnimatedScale(
                    scale: _cartBounce ? 1.15 : 1,
                    duration: Duration(milliseconds: reducedMotion ? 0 : 170),
                    child: CartButton(
                      key: _cartIconKey,
                      iconColor: AppColors.textPrimary,
                      iconSize: 20,
                      padding: const EdgeInsets.all(6),
                      showBadge: true,
                    ),
                  ),
                ),
              ]),
            ),
          ),
          ]),
        ),
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (_) {
          _scheduleVisibilityCheck();
          return false;
        },
        child: SingleChildScrollView(
          key: _scrollViewportKey,
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(13, 8, 13, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGallery(reducedMotion),
              const SizedBox(height: 18),
              _buildProductInformation(),
              const SizedBox(height: 20),
              if (colors.isNotEmpty) ...[
                const _SectionLabel('Color'),
                const SizedBox(height: 10),
                AppColorSelector(
                  colors: colors,
                  selectedColor: _selectedColor,
                  selectedBorderColor: AppColors.primary,
                  shadowOpacity: 0,
                  spacing: 13,
                  size: 34,
                  onColorSelected: (value) =>
                      setState(() => _selectedColor = value),
                ),
                const SizedBox(height: 18),
              ],
              if (variants.isNotEmpty) ...[
                ..._buildVariantGroups(variants, reducedMotion),
                const SizedBox(height: 14),
              ],
              _buildQuantityControl(),
              const SizedBox(height: 16),
              _buildInlineAddButton(reducedMotion, scale),
              const SizedBox(height: 22),
              _buildFeatures(),
              const SizedBox(height: 22),
              _buildDetailTabs(reducedMotion),
              if (relatedProducts.isNotEmpty) ...[
                const SizedBox(height: 22),
                _buildRelatedProducts(relatedProducts, scale),
              ],
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildStickyCart(reducedMotion),
    );
  }

  Widget _buildGallery(bool reducedMotion) {
    final discount = _discountPercent;
    return Column(children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(16),
          ),
          child: AspectRatio(
            aspectRatio: 0.98,
            child: Stack(children: [
              PageView.builder(
                key: _galleryKey,
                controller: _pageController,
                itemCount: _images.length,
                onPageChanged: (index) => setState(() => _imageIndex = index),
                itemBuilder: (context, index) => GestureDetector(
                  onTap: _openImage,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Hero(
                      tag: 'product-image-${widget.product.id}-$index',
                      child: DemoImages.network(
                        _images[index],
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.image_not_supported_outlined,
                          color: AppColors.textSecondary,
                          size: 58,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (discount != null)
                Positioned(
                  left: 12,
                  top: 12,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.promotionDiscount,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      child: Text('-$discount%',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          )),
                    ),
                  ),
                ),
              Positioned(
                top: 11,
                right: 11,
                child: _HeaderCircleButton(
                  icon: Icons.zoom_in,
                  tooltip: 'Ampliar imagen',
                  onPressed: _openImage,
                  size: 36,
                ),
              ),
              if (_images.length > 1)
                Positioned(
                  bottom: 12,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_images.length, (index) {
                      final selected = index == _imageIndex;
                      return Semantics(
                        label: 'Imagen ${index + 1} de ${_images.length}',
                        selected: selected,
                        child: AnimatedContainer(
                          duration:
                              Duration(milliseconds: reducedMotion ? 0 : 220),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: selected ? 20 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary
                                : AppColors.carouselIndicatorInactive,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
            ]),
          ),
        ),
      ),
      if (_images.length > 1) ...[
        const SizedBox(height: 12),
        SizedBox(
          height: 66,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _images.length,
            separatorBuilder: (_, __) => const SizedBox(width: 9),
            itemBuilder: (context, index) {
              final selected = index == _imageIndex;
              return GestureDetector(
                key: ValueKey('product-thumbnail-$index'),
                onTap: () => _pageController.animateToPage(
                  index,
                  duration: Duration(milliseconds: reducedMotion ? 0 : 260),
                  curve: Curves.easeOutCubic,
                ),
                child: AnimatedContainer(
                  duration: Duration(milliseconds: reducedMotion ? 0 : 180),
                  width: 66,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.border,
                      width: selected ? 1.5 : 0.8,
                    ),
                  ),
                  child: DemoImages.network(_images[index],
                      fit: BoxFit.contain),
                ),
              );
            },
          ),
        ),
      ],
    ]);
  }

  Widget _buildProductInformation() {
    final currentPrice = double.tryParse(widget.product.price);
    final previousPrice = double.tryParse(widget.product.regularPrice);
    final shortDescription = _plainText(widget.product.shortDescription);
    const rating = 4.8;
    final category = widget.product.categories.isEmpty
        ? 'Catálogo demo'
        : widget.product.categories.first;
    final available = widget.product.stockStatus.toLowerCase() != 'outofstock';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Text(category,
              style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700)),
        ),
      ),
      const SizedBox(height: 9),
      Text(widget.product.name,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 21,
              height: 1.18,
              fontWeight: FontWeight.w700)),
      if (shortDescription.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(shortDescription,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 12, height: 1.4)),
      ],
      const SizedBox(height: 9),
      Row(children: [
        ...List.generate(
          5,
          (index) => Icon(
            rating >= index + 1 ? Icons.star : Icons.star_border,
            size: 16,
            color: AppColors.productRating,
          ),
        ),
        const SizedBox(width: 6),
        Text('${rating.toStringAsFixed(1)} · 128 reseñas demo',
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 11)),
      ]),
      const SizedBox(height: 12),
      Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 9, children: [
        if (_discountPercent != null && previousPrice != null)
          Text(CurrencyFormatter.formatPrice(previousPrice.toStringAsFixed(2)),
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                decoration: TextDecoration.lineThrough,
              )),
        Text(
          CurrencyFormatter.formatPrice(
              (currentPrice ?? 0).toStringAsFixed(2)),
          style: const TextStyle(
              color: AppColors.primary,
              fontSize: 23,
              fontWeight: FontWeight.w800),
        ),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        Icon(Icons.circle, size: 9,
            color: available ? AppColors.primary : AppColors.textSecondary),
        const SizedBox(width: 7),
        Text(available ? 'Disponible · producto demo' : 'Agotado · demo',
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 11)),
      ]),
    ]);
  }

  List<Widget> _buildVariantGroups(
      List<(String, String)> variants, bool reducedMotion) {
    final groups = <String, List<String>>{};
    for (final (label, value) in variants) {
      groups.putIfAbsent(label, () => []).add(value);
    }
    return groups.entries.map((entry) {
      final selected = _selectedVariants[entry.key] ?? entry.value.first;
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _SectionLabel(entry.key),
          const SizedBox(height: 9),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: entry.value
                .map((value) => _VariantChip(
                      label: value,
                      selected: value == selected,
                      duration: reducedMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 160),
                      onTap: () => setState(
                          () => _selectedVariants[entry.key] = value),
                    ))
                .toList(),
          ),
        ]),
      );
    }).toList();
  }

  Widget _buildQuantityControl() => Row(children: [
        const Expanded(child: _SectionLabel('Cantidad')),
        _QuantityButton(
          icon: Icons.remove,
          tooltip: 'Restar cantidad',
          onPressed: _quantity > 1
              ? () => setState(() => _quantity--)
              : null,
        ),
        SizedBox(
          width: 42,
          child: Center(
            child: Text('$_quantity',
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700)),
          ),
        ),
        _QuantityButton(
          icon: Icons.add,
          tooltip: 'Sumar cantidad',
          onPressed: _quantity < 99
              ? () => setState(() => _quantity++)
              : null,
        ),
      ]);

  Widget _buildInlineAddButton(bool reducedMotion, double scale) =>
      AnimatedOpacity(
        key: const ValueKey('detail-inline-opacity'),
        duration: Duration(milliseconds: reducedMotion ? 0 : 160),
        opacity: _showStickyCart ? 0 : 1,
        child: IgnorePointer(
          ignoring: _showStickyCart,
          child: Semantics(
            hidden: _showStickyCart,
            child: AnimatedScale(
              scale: _buttonPressed ? .97 : 1,
              duration: Duration(milliseconds: reducedMotion ? 0 : 120),
              child: SizedBox(
                key: _addButtonKey,
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  key: const ValueKey('detail-inline-add'),
                  onPressed: _isAdding
                      ? null
                      : () => _addToCart(sourceButtonKey: _addButtonKey),
                  icon: _isAdding
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.background),
                        )
                      : const Icon(Icons.shopping_cart_outlined,
                          color: AppColors.background, size: 19),
                  label: Text(_isAdding ? 'Agregando…' : 'Agregar al carrito',
                      style: TextStyle(
                          color: AppColors.background,
                          fontSize: 13 * scale,
                          fontWeight: FontWeight.w800)),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.background,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildStickyCart(bool reducedMotion) => SafeArea(
        top: false,
        child: AnimatedContainer(
          key: const ValueKey('detail-sticky-cart'),
          duration: Duration(milliseconds: reducedMotion ? 0 : 220),
          curve: Curves.easeOutCubic,
          height: _showStickyCart ? 82 : 0,
          clipBehavior: Clip.hardEdge,
          decoration: const BoxDecoration(color: AppColors.background),
          child: _showStickyCart
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(13, 8, 13, 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Precio demo',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10)),
                            Text(CurrencyFormatter.formatPrice(
                                widget.product.price),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        key: _stickyAddButtonKey,
                        height: 44,
                        child: FilledButton.icon(
                          onPressed: _isAdding
                              ? null
                              : () => _addToCart(
                                  sourceButtonKey: _stickyAddButtonKey),
                          icon: const Icon(Icons.shopping_cart_outlined,
                              color: AppColors.background, size: 18),
                          label: const Text('Agregar',
                              style: TextStyle(
                                  color: AppColors.background,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800)),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ]),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      );

  Widget _buildFeatures() {
    final attributes = _additionalAttributes;
    final entries = attributes.entries.take(4).toList();
    if (entries.isEmpty) {
      entries.add(const MapEntry('Catálogo', 'Producto ficticio de demostración'));
      entries.add(const MapEntry('Disponibilidad', 'Muestra local'));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _SectionLabel('Características'),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: entries
              .map((entry) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(children: [
                      const Icon(Icons.check_circle_outline,
                          color: AppColors.primary, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(entry.key,
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 11)),
                      ),
                      Flexible(
                        flex: 2,
                        child: Text(entry.value,
                            textAlign: TextAlign.end,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ),
                    ]),
                  ))
              .toList(),
        ),
      ),
    ]);
  }

  Widget _buildDetailTabs(bool reducedMotion) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TabBar(
            controller: _tabController,
            isScrollable: false,
            indicatorColor: AppColors.primary,
            indicatorWeight: 2,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            labelStyle:
                const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            tabs: const [
              Tab(text: 'Descripción'),
              Tab(text: 'Especificaciones'),
              Tab(text: 'Reseñas'),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedSize(
            duration: Duration(milliseconds: reducedMotion ? 0 : 220),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: Duration(milliseconds: reducedMotion ? 0 : 180),
              child: KeyedSubtree(
                key: ValueKey(_selectedTab),
                child: _buildTabContent(),
              ),
            ),
          ),
        ],
      );

  Widget _buildTabContent() {
    switch (_selectedTab) {
      case 1:
        final attributes = _additionalAttributes;
        if (attributes.isEmpty) {
          return const Text('Sin especificaciones adicionales para esta muestra.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12));
        }
        return AppProductAttributes(
          attributes: attributes.entries
              .map((entry) => '${entry.key}: ${entry.value}')
              .toList(),
          excludeAttributes: const [],
          backgroundColor: AppColors.surface,
          padding: const EdgeInsets.all(13),
        );
      case 2:
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text('4.8',
                    style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.w800)),
                SizedBox(width: 8),
                Icon(Icons.star, color: AppColors.productRating, size: 19),
                SizedBox(width: 5),
                Expanded(
                  child: Text('128 reseñas de demostración',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 11)),
                ),
              ]),
              SizedBox(height: 6),
              Text('Las valoraciones son ficticias y solo ilustrativas.',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
        );
      default:
        final description = _plainText(widget.product.description);
        return Text(
          description.isEmpty
              ? 'Descripción de demostración no disponible.'
              : description,
          style: const TextStyle(
              color: AppColors.textSecondary, fontSize: 12, height: 1.5),
        );
    }
  }

  Widget _buildRelatedProducts(List<Product> products, double scale) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('También te puede interesar',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          SizedBox(
            height: 218 * scale,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) => SizedBox(
                width: 158,
                child: CannalandProductCard(
                  product: products[index],
                  rating: 4.7,
                ),
              ),
            ),
          ),
        ],
      );
}

class _CannalandWordmark extends StatelessWidget {
  const _CannalandWordmark({this.fontSize = 17});

  final double fontSize;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.eco, color: AppColors.primary, size: fontSize + 5),
        const SizedBox(width: 3),
        Text.rich(TextSpan(children: [
          TextSpan(
              text: 'CANNA',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.6)),
          TextSpan(
              text: 'LAND',
              style: TextStyle(
                  color: AppColors.primary,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.6)),
        ])),
      ]);
}

class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 38,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: IconButton(
          onPressed: onPressed,
          tooltip: tooltip,
          padding: EdgeInsets.zero,
          icon: Icon(icon, size: 19, color: AppColors.textPrimary),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.border, width: .8),
            shape: const CircleBorder(),
          ),
        ),
      );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Text(label,
      style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w700));
}

class _VariantChip extends StatelessWidget {
  const _VariantChip({
    required this.label,
    required this.selected,
    required this.duration,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: duration,
        decoration: BoxDecoration(
          color: selected ? AppColors.surface : AppColors.background,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.4 : .8),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            child: Text(label,
                style: TextStyle(
                    color: selected
                        ? AppColors.primary
                        : AppColors.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600)),
          ),
        ),
      );
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: 36,
        child: IconButton(
          onPressed: onPressed,
          tooltip: tooltip,
          padding: EdgeInsets.zero,
          icon: Icon(icon, size: 18),
          style: IconButton.styleFrom(
            foregroundColor: onPressed == null
                ? AppColors.textSecondary
                : AppColors.primary,
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.border),
            shape: const CircleBorder(),
          ),
        ),
      );
}

const List<Product> _demoRelatedProducts = [
  Product(
    id: -1101,
    name: 'Organizador modular demo',
    slug: 'organizador-modular-demo',
    permalink: '',
    description: 'Artículo ficticio para demostración.',
    shortDescription: '',
    price: '129.00',
    regularPrice: '129.00',
    salePrice: '',
    imageUrls: ['assets/images/headset.png'],
    categories: ['Accesorios demo'],
    attributes: [],
    stockStatus: 'instock',
    priceHtml: '',
  ),
  Product(
    id: -1102,
    name: 'Estuche reutilizable demo',
    slug: 'estuche-reutilizable-demo',
    permalink: '',
    description: 'Artículo ficticio para demostración.',
    shortDescription: '',
    price: '89.00',
    regularPrice: '89.00',
    salePrice: '',
    imageUrls: ['assets/images/headset.png'],
    categories: ['Accesorios demo'],
    attributes: [],
    stockStatus: 'instock',
    priceHtml: '',
  ),
  Product(
    id: -1103,
    name: 'Botella térmica demo',
    slug: 'botella-termica-demo',
    permalink: '',
    description: 'Artículo ficticio para demostración.',
    shortDescription: '',
    price: '159.00',
    regularPrice: '159.00',
    salePrice: '',
    imageUrls: ['assets/images/headset.png'],
    categories: ['Accesorios demo'],
    attributes: [],
    stockStatus: 'instock',
    priceHtml: '',
  ),
];
