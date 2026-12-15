import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

class ProductoImagen extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;

  const ProductoImagen({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  static final Set<String> _registered = {};

  @override
  Widget build(BuildContext context) {
    final limpio = url.trim();
    if (limpio.isEmpty) {
      return const Center(
        child: Icon(Icons.devices_other, size: 42, color: Colors.grey),
      );
    }
    if (limpio.startsWith('assets/')) {
      return Image.asset(
        limpio,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => const Center(
          child: Icon(Icons.devices_other, size: 42, color: Colors.grey),
        ),
      );
    }

    final viewType = 'se-img-${fit.name}-$limpio';
    if (!_registered.contains(viewType)) {
      _registered.add(viewType);
      ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
        final img = web.HTMLImageElement()
          ..src = limpio
          ..alt = ''
          ..loading = 'lazy'
          ..style.width = '100%'
          ..style.height = '100%'
          ..style.objectFit = fit == BoxFit.cover ? 'cover' : 'contain'
          ..style.pointerEvents = 'none'
          ..style.userSelect = 'none'
          ..style.border = 'none'
          ..style.display = 'block';
        return img;
      });
    }

    return SizedBox(
      width: width,
      height: height,
      child: IgnorePointer(
        child: HtmlElementView(viewType: viewType),
      ),
    );
  }
}
