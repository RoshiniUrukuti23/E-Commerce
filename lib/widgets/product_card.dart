// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../main.dart';
import '../models/product.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  final Product product;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: const Border.fromBorderSide(BorderSide(color: kBorderColor)),
        boxShadow: const [
          BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ProductImage(
              imageUrl: product.imageUrl,
              fallbackIcon: product.icon,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 36,
                  child: Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: kTextMain,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '₹${formatInrPrice(product.price)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: kPrimaryPink,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 36,
                  child: ElevatedButton(
                    onPressed: onAddToCart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryPink,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_shopping_cart_rounded, size: 14),
                        SizedBox(width: 4),
                        Text('Add to Cart',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            maxLines: 1),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imageUrl,
    required this.fallbackIcon,
    this.iconSize = 44,
  });

  final String imageUrl;
  final IconData fallbackIcon;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;
    if (imageUrl.isEmpty) {
      imageWidget = Center(child: Icon(fallbackIcon, size: iconSize, color: kPrimaryPink.withAlpha(180)));
    } else if (imageUrl.startsWith('assets/')) {
      imageWidget = Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) =>
            Center(child: Icon(fallbackIcon, size: iconSize, color: kPrimaryPink.withAlpha(180))),
      );
    } else {
      imageWidget = Image.network(
        imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (_, child, prog) {
          if (prog == null) return child;
          return Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                  strokeWidth: 2,
                  value: prog.expectedTotalBytes != null
                      ? prog.cumulativeBytesLoaded / prog.expectedTotalBytes!
                      : null,
                  color: kPrimaryPink),
            ),
          );
        },
        errorBuilder: (_, __, ___) =>
            Center(child: Icon(fallbackIcon, size: iconSize, color: kPrimaryPink.withAlpha(180))),
      );
    }

    return Container(
      color: kLightPink,
      child: imageWidget,
    );
  }
}

String formatInrPrice(double price) {
  final isWhole = price == price.roundToDouble();
  final raw = isWhole ? price.toInt().toString() : price.toStringAsFixed(2);
  final parts = raw.split('.');
  final intPart = parts[0];
  if (intPart.length <= 3) return raw;
  final last3 = intPart.substring(intPart.length - 3);
  final rest = intPart.substring(0, intPart.length - 3);
  final buf = StringBuffer();
  for (var i = 0; i < rest.length; i++) {
    buf.write(rest[i]);
    final fromEnd = rest.length - 1 - i;
    if (fromEnd > 0 && fromEnd.isEven) buf.write(',');
  }
  final formatted = '${buf.toString()},$last3';
  return parts.length > 1 ? '$formatted.${parts[1]}' : formatted;
}
