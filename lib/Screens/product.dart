import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ntl_store/Controller/cart_Controller.dart';
import 'package:ntl_store/Model/product_model.dart';
import 'package:ntl_store/Screens/product_details.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;

  const ProductCard({super.key, required this.product});

  String get placeholderUrl =>
      'https://dummyjson.com/image/300x300/172554/ffffff?text=Product+${product.id}';

  // ---------- Sizing helpers (shared with HomePage) ----------

  static const double _lineHeight = 1.35; // generous estimate of line height
  static const double _imageRatio = 0.75; // image height = width * 0.75

  static bool _isCompact(double width) => width < 160;

  /// Text scale clamped to the same range used inside the card.
  static double clampedTextScale(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(
      context,
    ).clamp(minScaleFactor: 0.8, maxScaleFactor: 1.1);
    return scaler.scale(100) / 100;
  }

  /// Exact card height for a given card width and text scale.
  static double cardHeight(double cardWidth, double textScale) {
    final compact = _isCompact(cardWidth);

    final padding = compact ? 8.0 : 10.0;
    final categoryFont = compact ? 9.0 : 10.0;
    final titleFont = compact ? 12.0 : 14.0;
    final priceFont = compact ? 12.0 : 14.0;
    final ratingFont = compact ? 11.0 : 12.0;
    final starSize = compact ? 14.0 : 16.0;
    final buttonHeight = compact ? 30.0 : 36.0;

    final imageHeight = cardWidth * _imageRatio;

    final categoryHeight = categoryFont * textScale * _lineHeight;
    final titleHeight = titleFont * textScale * _lineHeight * 2; // 2 lines
    final ratingRowHeight = [
      starSize,
      ratingFont * textScale * _lineHeight,
      priceFont * textScale * _lineHeight,
    ].reduce((a, b) => a > b ? a : b);

    const gapAfterCategory = 4.0;
    const minGapBeforeRating = 6.0;
    const gapBeforeButton = 6.0;
    const safety = 4.0;

    final detailsHeight =
        padding * 2 +
        categoryHeight +
        gapAfterCategory +
        titleHeight +
        minGapBeforeRating +
        ratingRowHeight +
        gapBeforeButton +
        buttonHeight +
        safety;

    return imageHeight + detailsHeight;
  }

  // ---------- Build ----------

  @override
  Widget build(BuildContext context) {
    final cartController = Get.isRegistered<CartController>()
        ? Get.find<CartController>()
        : Get.put(CartController());

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth;
        final isCompact = _isCompact(cardWidth);

        final buttonHeight = isCompact ? 30.0 : 36.0;
        final buttonFont = isCompact ? 10.0 : 12.0;
        final iconSize = isCompact ? 13.0 : 15.0;
        final categoryFont = isCompact ? 9.0 : 10.0;
        final titleFont = isCompact ? 12.0 : 14.0;
        final priceFont = isCompact ? 12.0 : 14.0;
        final detailsPadding = isCompact ? 8.0 : 10.0;

        final mediaQuery = MediaQuery.of(context);
        final clampedScaler = mediaQuery.textScaler.clamp(
          minScaleFactor: 0.8,
          maxScaleFactor: 1.1,
        );

        return GestureDetector(
          onTap: () => Get.to(() => ProductDetailPage(productId: product.id)),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // PRODUCT IMAGE (fixed height from width)
                SizedBox(
                  height: cardWidth * _imageRatio,
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: Container(
                      color: const Color(0xFFF1F3F8),
                      child: Image.network(
                        product.thumbnail.isNotEmpty
                            ? product.thumbnail
                            : placeholderUrl,
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Image.network(
                            placeholderUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Icon(
                                  Icons.image_not_supported_outlined,
                                  size: 45,
                                  color: Colors.grey,
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // PRODUCT DETAILS (fills the rest; height matches cardHeight())
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(detailsPadding),
                    child: MediaQuery(
                      data: mediaQuery.copyWith(textScaler: clampedScaler),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.category.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: categoryFont,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            product.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: titleFont,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF172554),
                            ),
                          ),
                          const Spacer(),

                          // PRICE AND RATING
                          Row(
                            children: [
                              Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: isCompact ? 14 : 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                product.rating.toStringAsFixed(1),
                                style: TextStyle(fontSize: isCompact ? 11 : 12),
                              ),
                              const Spacer(),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    '\$${product.price.toStringAsFixed(2)}',
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: priceFont,
                                      color: const Color(0xFF172554),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),

                          // ADD TO CART BUTTON
                          SizedBox(
                            width: double.infinity,
                            height: buttonHeight,
                            child: ElevatedButton(
                              onPressed: () =>
                                  cartController.addToCart(product),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF172554),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.add_shopping_cart,
                                      size: iconSize,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Add to Cart',
                                      maxLines: 1,
                                      style: TextStyle(fontSize: buttonFont),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
