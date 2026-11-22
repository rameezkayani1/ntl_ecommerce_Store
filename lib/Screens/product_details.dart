import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ntl_store/Controller/cart_Controller.dart';
import 'package:ntl_store/Controller/product_detail.dart';
import 'package:ntl_store/Model/Product_detail.dart';
import 'package:ntl_store/Screens/cart.dart';

const _navy = Color(0xFF172554);

class ProductDetailPage extends StatefulWidget {
  final int productId;

  const ProductDetailPage({super.key, required this.productId});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late final ProductDetailController controller;
  late final CartController cartController;
  final PageController pageController = PageController();

  /// Quantity chosen with the +/- stepper before adding to the cart.
  final RxInt quantity = 1.obs;

  String get _tag => 'product_${widget.productId}';

  @override
  void initState() {
    super.initState();
    cartController = Get.isRegistered<CartController>()
        ? Get.find<CartController>()
        : Get.put(CartController());
    controller = Get.put(ProductDetailController(widget.productId), tag: _tag);
  }

  @override
  void dispose() {
    pageController.dispose();
    Get.delete<ProductDetailController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        title: const Text(
          'Product Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Obx(() {
            return Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  onPressed: () => Get.to(() => CartPage()),
                  icon: const Icon(Icons.shopping_cart_outlined, size: 27),
                ),
                if (cartController.totalItems > 0)
                  Positioned(
                    right: 3,
                    top: 3,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${cartController.totalItems}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          }),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 50, color: Colors.red),
                const SizedBox(height: 12),
                Text(controller.errorMessage.value),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: controller.fetchDetail,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final p = controller.product.value;
        if (p == null) return const SizedBox.shrink();

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _gallery(p),
              _mainInfo(p),
              _section(
                'Description',
                Text(p.description, style: const TextStyle(height: 1.5)),
              ),
              _section('Details', _detailsTable(p)),
              if (p.tags.isNotEmpty) _section('Tags', _tags(p)),
              _section('Reviews (${p.reviews.length})', _reviews(p)),
              const SizedBox(height: 24),
            ],
          ),
        );
      }),
      bottomNavigationBar: Obx(() {
        final p = controller.product.value;
        if (p == null) return const SizedBox.shrink();

        final inCart = _inCart(p.id);
        final remaining = p.stock - inCart;
        final canAdd = remaining > 0;
        final qty = quantity.value.clamp(1, canAdd ? remaining : 1).toInt();
        final total = p.discountedPrice * qty;

        String buttonText = 'Add to Cart';
        if (p.stock <= 0) {
          buttonText = 'Out of Stock';
        } else if (!canAdd) {
          buttonText = 'Max stock already in cart';
        }

        return Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        Text(
                          '\$${total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: _navy,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    _quantityStepper(qty, remaining, canAdd),
                  ],
                ),
                if (inCart > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '$inCart already in your cart',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: canAdd
                        ? () {
                            cartController.addToCart(
                              p.toProduct(),
                              quantity: qty,
                            );
                            quantity.value = 1;
                          }
                        : null,
                    icon: const Icon(Icons.add_shopping_cart),
                    label: Text(
                      buttonText,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _navy,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  /// How many of this product are already in the cart.
  int _inCart(int productId) {
    return cartController.cartItems
        .where((item) => item.product.id == productId)
        .fold(0, (sum, item) => sum + item.quantity);
  }

  Widget _quantityStepper(int qty, int remaining, bool canAdd) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: qty > 1 ? () => quantity.value = qty - 1 : null,
            icon: const Icon(Icons.remove),
            visualDensity: VisualDensity.compact,
          ),
          SizedBox(
            width: 32,
            child: Center(
              child: Text(
                '$qty',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: canAdd && qty < remaining
                ? () => quantity.value = qty + 1
                : null,
            icon: const Icon(Icons.add),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  // ---------- IMAGE GALLERY ----------
  Widget _gallery(ProductDetailModel p) {
    final images = p.gallery;

    if (images.isEmpty) {
      return Container(
        height: 280,
        color: Colors.white,
        child: const Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            size: 60,
            color: Colors.grey,
          ),
        ),
      );
    }

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          SizedBox(
            height: 300,
            child: PageView.builder(
              controller: pageController,
              itemCount: images.length,
              onPageChanged: (i) => controller.currentImage.value = i,
              itemBuilder: (context, index) {
                return Image.network(
                  images[index],
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      size: 60,
                      color: Colors.grey,
                    ),
                  ),
                );
              },
            ),
          ),
          if (images.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Obx(() {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(images.length, (i) {
                    final active = controller.currentImage.value == i;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: active ? 18 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active ? _navy : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                );
              }),
            ),
        ],
      ),
    );
  }

  // ---------- TITLE / PRICE / RATING ----------
  Widget _mainInfo(ProductDetailModel p) {
    Color statusColor;
    switch (p.availabilityStatus.toLowerCase()) {
      case 'in stock':
        statusColor = Colors.green;
        break;
      case 'low stock':
        statusColor = Colors.orange;
        break;
      default:
        statusColor = Colors.red;
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${p.category.toUpperCase()}${p.brand.isNotEmpty ? '  •  ${p.brand}' : ''}',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            p.title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _navy,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 20),
              const SizedBox(width: 4),
              Text(
                p.rating.toStringAsFixed(2),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '  (${p.reviews.length} reviews)',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${p.discountedPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: _navy,
                ),
              ),
              if (p.hasDiscount) ...[
                const SizedBox(width: 10),
                Text(
                  '\$${p.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '-${p.discountPercentage.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  p.availabilityStatus.isEmpty
                      ? 'Unknown'
                      : p.availabilityStatus,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${p.stock} left',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- GENERIC SECTION WRAPPER ----------
  Widget _section(String title, Widget child) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _navy,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  // ---------- DETAILS TABLE ----------
  Widget _detailsTable(ProductDetailModel p) {
    final rows = <MapEntry<String, String>>[
      if (p.brand.isNotEmpty) MapEntry('Brand', p.brand),
      if (p.sku.isNotEmpty) MapEntry('SKU', p.sku),
      MapEntry('Weight', '${p.weight.toStringAsFixed(1)} kg'),
      if (p.dimensions != null)
        MapEntry('Dimensions (W x H x D)', '${p.dimensions}'),
      MapEntry('Min. order', '${p.minimumOrderQuantity}'),
      if (p.warrantyInformation.isNotEmpty)
        MapEntry('Warranty', p.warrantyInformation),
      if (p.shippingInformation.isNotEmpty)
        MapEntry('Shipping', p.shippingInformation),
      if (p.returnPolicy.isNotEmpty) MapEntry('Returns', p.returnPolicy),
    ];

    return Column(
      children: rows.map((row) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: Text(
                  row.key,
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
              Expanded(
                flex: 5,
                child: Text(
                  row.value,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ---------- TAGS ----------
  Widget _tags(ProductDetailModel p) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: p.tags
          .map(
            (t) => Chip(
              label: Text(t, style: const TextStyle(fontSize: 12)),
              backgroundColor: const Color(0xFFF1F3F8),
              side: BorderSide.none,
            ),
          )
          .toList(),
    );
  }

  // ---------- REVIEWS ----------
  Widget _reviews(ProductDetailModel p) {
    if (p.reviews.isEmpty) {
      return const Text('No reviews yet', style: TextStyle(color: Colors.grey));
    }

    return Column(
      children: p.reviews.map((r) {
        final d = r.date;
        final dateText = d == null
            ? ''
            : '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF6F7FB),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: _navy,
                    child: Text(
                      r.reviewerName.isNotEmpty
                          ? r.reviewerName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      r.reviewerName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(
                    dateText,
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < r.rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 16,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(r.comment),
            ],
          ),
        );
      }).toList(),
    );
  }
}
