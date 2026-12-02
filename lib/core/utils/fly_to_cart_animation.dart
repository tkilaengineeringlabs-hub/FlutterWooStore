import 'dart:math' as math;

import 'package:ecommerce_app/core/demo/demo_images.dart';
import 'package:flutter/material.dart';
import 'package:ecommerce_app/features/products/domain/entities/product.dart';

class FlyToCartAnimation {
  static void animate({
    required BuildContext context,
    required GlobalKey imageKey,
    required GlobalKey cartIconKey,
    required Product product,
    required VoidCallback onComplete,
    Duration duration = const Duration(milliseconds: 500),
    bool curvedPath = false,
    bool centered = false,
  }) {
    final sourceBox = imageKey.currentContext?.findRenderObject() as RenderBox?;
    final cartBox =
        cartIconKey.currentContext?.findRenderObject() as RenderBox?;

    if (sourceBox == null || cartBox == null) {
      onComplete();
      return;
    }

    var sourcePosition = sourceBox.localToGlobal(Offset.zero);
    var cartPosition = cartBox.localToGlobal(Offset.zero);
    if (centered) {
      sourcePosition += Offset(
        (sourceBox.size.width - 100) / 2,
        (sourceBox.size.height - 100) / 2,
      );
      cartPosition += Offset(
        (cartBox.size.width - 32) / 2,
        (cartBox.size.height - 32) / 2,
      );
    }

    late final OverlayEntry overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => _AnimatedProductImage(
        sourcePosition: sourcePosition,
        cartPosition: cartPosition,
        imageUrl: product.imageUrls.isNotEmpty
            ? product.imageUrls.first
            : 'assets/images/headset.png',
        duration: duration,
        curvedPath: curvedPath,
        onComplete: () {
          overlayEntry.remove();
          onComplete();
        },
      ),
    );

    Overlay.of(context).insert(overlayEntry);
  }
}

class _AnimatedProductImage extends StatefulWidget {
  final Offset sourcePosition;
  final Offset cartPosition;
  final String imageUrl;
  final VoidCallback onComplete;
  final Duration duration;
  final bool curvedPath;

  const _AnimatedProductImage({
    required this.sourcePosition,
    required this.cartPosition,
    required this.imageUrl,
    required this.onComplete,
    required this.duration,
    required this.curvedPath,
  });

  @override
  State<_AnimatedProductImage> createState() => _AnimatedProductImageState();
}

class _AnimatedProductImageState extends State<_AnimatedProductImage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _opacityAnimation;
  late final Animation<Offset> _positionAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.3).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _positionAnimation = Tween<Offset>(
      begin: widget.sourcePosition,
      end: widget.cartPosition,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.forward().then((_) => widget.onComplete());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        var position = _positionAnimation.value;
        if (widget.curvedPath) {
          final progress = _controller.value;
          final start = widget.sourcePosition;
          final end = widget.cartPosition;
          final control = Offset(
            (start.dx + end.dx) / 2,
            (start.dy + end.dy) / 2 -
                math.min(100.0, (start.dy - end.dy).abs() * .18 + 48),
          );
          final remaining = 1 - progress;
          position = Offset(
            remaining * remaining * start.dx +
                2 * remaining * progress * control.dx +
                progress * progress * end.dx,
            remaining * remaining * start.dy +
                2 * remaining * progress * control.dy +
                progress * progress * end.dy,
          );
        }
        return Positioned(
          left: position.dx,
          top: position.dy,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: DemoImages.network(
                widget.imageUrl,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
            ),
          ),
        );
      },
    );
  }
}
