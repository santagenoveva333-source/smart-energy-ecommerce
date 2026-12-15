import 'package:flutter/material.dart';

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

  @override
  Widget build(BuildContext context) {
    if (url.trim().isEmpty) {
      return const Center(
        child: Icon(Icons.devices_other, size: 42, color: Colors.grey),
      );
    }
    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => const Center(
          child: Icon(Icons.devices_other, size: 42, color: Colors.grey),
        ),
      );
    }
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(Icons.devices_other, size: 42, color: Colors.grey),
      ),
    );
  }
}
