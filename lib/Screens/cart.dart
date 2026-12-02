import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ntl_store/Screens/Home_screen.dart';
import 'package:ntl_store/Screens/profle.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ntl_store/Controller/cart_Controller.dart';

const Color kNavy = Color(0xFF172554);
const Color kBg = Color(0xFFF6F7FB);

// ============================================================
// 1. MODELS
// ============================================================
class OrderItem {
  final int productId;
  final String title;
  final double price;
  final String thumbnail;
  final int quantity;

  OrderItem({
    required this.productId,
    required this.title,
    required this.price,
    required this.thumbnail,
    required this.quantity,
  });

  double get lineTotal => price * quantity;

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'title': title,
    'price': price,
    'thumbnail': thumbnail,
    'quantity': quantity,
  };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json['productId'] as int,
    title: json['title'] as String,
    price: (json['price'] as num).toDouble(),
    thumbnail: (json['thumbnail'] ?? '') as String,
    quantity: json['quantity'] as int,
  );
}

class OrderModel {
  final String id;
  final DateTime date;
  final List<OrderItem> items;
  final int totalItems;
  final double subtotal;
  final String status;

  OrderModel({
    required this.id,
    required this.date,
    required this.items,
    required this.totalItems,
    required this.subtotal,
    this.status = 'Processing',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'items': items.map((e) => e.toJson()).toList(),
    'totalItems': totalItems,
    'subtotal': subtotal,
    'status': status,
  };

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    items: (json['items'] as List)
        .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
    totalItems: json['totalItems'] as int,
    subtotal: (json['subtotal'] as num).toDouble(),
    // old saved orders have no status, so default it
    status: (json['status'] ?? 'Processing') as String,
  );
}

// ============================================================
// 2. ORDER CONTROLLER (SharedPreferences)
// ============================================================
class OrderController extends GetxController {
  static const _key = 'saved_orders';
  final orders = <OrderModel>[].obs;

  /// Completes when saved orders have been read from disk.
  /// placeOrder() waits for this so old orders are never overwritten.
  late final Future<void> ready;

  /// permanent: true => GetX never deletes it when pages are removed
  static OrderController get to => Get.isRegistered<OrderController>()
      ? Get.find<OrderController>()
      : Get.put(OrderController(), permanent: true);

  @override
  void onInit() {
    super.onInit();
    ready = loadOrders();
  }

  Future<void> loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    final loaded = <OrderModel>[];
    for (final e in list) {
      try {
        loaded.add(OrderModel.fromJson(jsonDecode(e)));
      } catch (_) {
        // skip any corrupted entry instead of losing everything
      }
    }
    orders.assignAll(loaded);
  }

  Future<OrderModel> placeOrder({
    required List<OrderItem> items,
    required int totalItems,
    required double subtotal,
  }) async {
    await ready; // IMPORTANT: make sure old orders are loaded first

    final now = DateTime.now();
    final order = OrderModel(
      id: 'ORD${now.millisecondsSinceEpoch}',
      date: now,
      items: items,
      totalItems: totalItems,
      subtotal: subtotal,
    );
    orders.insert(0, order); // newest first
    await _save();
    return order;
  }

  Future<void> removeOrder(String id) async {
    await ready;
    orders.removeWhere((o) => o.id == id);
    await _save();
  }

  Future<void> clearOrders() async {
    await ready;
    orders.clear();
    await _save();
  }

  double get totalSpent => orders.fold(0.0, (sum, o) => sum + o.subtotal);

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      orders.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }
}

// ============================================================
// 3. CART PAGE
// ============================================================
class CartPage extends StatelessWidget {
  const CartPage({super.key});

  Future<void> _checkout(CartController cartController) async {
    if (cartController.cartItems.isEmpty) return;
    if (cartController.isCheckingOut.value) return; // prevent double tap
    cartController.isCheckingOut.value = true;

    try {
      final items = cartController.cartItems
          .map(
            (c) => OrderItem(
              productId: c.product.id,
              title: c.product.title,
              price: c.product.price,
              thumbnail: c.product.thumbnail,
              quantity: c.quantity,
            ),
          )
          .toList();

      // Save BEFORE clearing the cart
      await OrderController.to.placeOrder(
        items: items,
        totalItems: cartController.totalItems,
        subtotal: cartController.subtotal,
      );

      cartController.clearCart();
      cartController.isCheckingOut.value = false;

      // Show success dialog, wait for the user's choice
      final result = await Get.dialog<String>(
        const OrderSuccessDialog(),
        barrierDismissible: false,
      );

      if (result == 'track') {
        Get.off(() => OrdersPage()); // your orders screen
      } else {
        Get.off(() => HomePage());
      }
    } catch (e) {
      cartController.isCheckingOut.value = false;
      Get.snackbar('Error', 'Could not place order. Please try again.');
    }
  }

  // Future<void> _checkout(CartController cartController) async {
  //   if (cartController.cartItems.isEmpty) return;
  //   if (cartController.isCheckingOut.value) return; // prevent double tap
  //   cartController.isCheckingOut.value = true;

  //   try {
  //     final items = cartController.cartItems
  //         .map(
  //           (c) => OrderItem(
  //             productId: c.product.id,
  //             title: c.product.title,
  //             price: c.product.price,
  //             thumbnail: c.product.thumbnail,
  //             quantity: c.quantity,
  //           ),
  //         )
  //         .toList();

  //     // Save BEFORE clearing the cart
  //     final order = await OrderController.to.placeOrder(
  //       items: items,
  //       totalItems: cartController.totalItems,
  //       subtotal: cartController.subtotal,
  //     );

  //     cartController.clearCart();
  //     cartController.isCheckingOut.value = false;

  //     Get.off(() => HomePage());
  //   } catch (e) {
  //     cartController.isCheckingOut.value = false;
  //     Get.snackbar('Error', 'Could not place order. Please try again.');
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<CartController>();
    OrderController.to; // make sure it is created & loading early

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kNavy,
        foregroundColor: Colors.white,
        title: const Text(
          'My Cart',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => Get.to(() => const OrdersPage()),
            icon: const Icon(Icons.receipt_long),
            tooltip: 'My Orders',
          ),
          IconButton(
            onPressed: cartController.clearCart,
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear cart',
          ),
        ],
      ),
      body: Obx(() {
        if (cartController.cartItems.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.shopping_cart_outlined,
                  size: 80,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Your cart is empty!',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kNavy,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Continue Shopping'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Get.to(() => const OrdersPage()),
                  child: const Text('Place an Order'),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: cartController.cartItems.length,
                itemBuilder: (context, index) {
                  final item = cartController.cartItems[index];
                  final product = item.product;

                  return Card(
                    color: Colors.white,
                    elevation: 1,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              product.thumbnail,
                              width: 85,
                              height: 85,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return const SizedBox(
                                  width: 85,
                                  height: 85,
                                  child: Icon(Icons.image_not_supported),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '\$${product.price.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    color: kNavy,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed: () =>
                                          cartController.decreaseQuantity(item),
                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                      ),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 32,
                                        minHeight: 32,
                                      ),
                                    ),
                                    Text(
                                      '${item.quantity}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () =>
                                          cartController.increaseQuantity(item),
                                      icon: const Icon(
                                        Icons.add_circle_outline,
                                      ),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 32,
                                        minHeight: 32,
                                      ),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      onPressed: () =>
                                          cartController.removeItem(item),
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // CART TOTAL AND CHECKOUT
            Container(
              padding: const EdgeInsets.all(20),
              color: Colors.white,
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Items',
                          style: TextStyle(fontSize: 15),
                        ),
                        Text(
                          '${cartController.totalItems}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal', style: TextStyle(fontSize: 17)),
                        Text(
                          '\$${cartController.subtotal.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: kNavy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: cartController.isCheckingOut.value
                            ? null
                            : () => _checkout(cartController),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kNavy,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: cartController.isCheckingOut.value
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'Place an Order',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

// ============================================================
// 4. ORDER DETAILS PAGE
// ============================================================
class OrderDetailPage extends StatelessWidget {
  final OrderModel order;
  final bool fromCheckout;

  const OrderDetailPage({
    super.key,
    required this.order,
    this.fromCheckout = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kNavy,
        foregroundColor: Colors.white,
        title: const Text('Order Details'),
      ),
      body: Column(
        children: [
          if (fromCheckout)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.green.shade50,
              child: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green),
                  SizedBox(width: 10),
                  Text(
                    'Order placed successfully!',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Order ID: ${order.id}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(order.date.toString().substring(0, 16)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('Status: '),
                    _StatusChip(status: order.status),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: order.items.length,
              itemBuilder: (_, i) {
                final item = order.items[i];
                return Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: Image.network(
                      item.thumbnail,
                      width: 55,
                      height: 55,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.image_not_supported),
                    ),
                    title: Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '\$${item.price.toStringAsFixed(2)} x ${item.quantity}',
                    ),
                    trailing: Text(
                      '\$${item.lineTotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: kNavy,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(20),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Items'),
                      Text(
                        '${order.totalItems}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal', style: TextStyle(fontSize: 17)),
                      Text(
                        '\$${order.subtotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: kNavy,
                        ),
                      ),
                    ],
                  ),
                  if (fromCheckout) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kNavy,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => Get.off(() => const OrdersPage()),
                        child: const Text('Place an Order'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// 6. SMALL REUSABLE WIDGETS
// ============================================================
class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  Color get _color {
    switch (status) {
      case 'Delivered':
        return Colors.green;
      case 'Cancelled':
        return Colors.red;
      case 'Shipped':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: _color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white70)),
      ],
    );
  }
}

class OrderSuccessDialog extends StatelessWidget {
  const OrderSuccessDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated success check
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 800),
              curve: Curves.elasticOut,
              builder: (context, value, child) =>
                  Transform.scale(scale: value, child: child),
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 64,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Fade-in text
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 600),
              builder: (context, value, child) => Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 12 * (1 - value)),
                  child: child,
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'Order Placed!',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Thank you! Your order has been placed successfully.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.back(result: 'home'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Continue Shopping'),
              ),
            ),
            const SizedBox(height: 4),

            // Small "track order" text
            TextButton(
              onPressed: () => Get.back(result: 'track'),
              child: const Text(
                'Track order',
                style: TextStyle(
                  fontSize: 12,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
