import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ntl_store/Model/cart_Item.dart';
import 'package:ntl_store/Model/product_model.dart';
import 'package:ntl_store/Services/Auth_services.dart'; // must contain CartService

class CartController extends GetxController {
  final CartService _service = CartService();

  final RxList<CartItem> cartItems = <CartItem>[].obs;
  final RxBool isCheckingOut = false.obs;

  // Demo user ID. Replace with your logged-in user's ID.
  final int userId = 1;

  int get totalItems => cartItems.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => cartItems.fold(
    0.0,
    (sum, item) => sum + (item.product.price * item.quantity),
  );

  void addToCart(ProductModel product, {int quantity = 1}) {
    final index = cartItems.indexWhere((item) => item.product.id == product.id);

    if (index >= 0) {
      cartItems[index].quantity += quantity;
      cartItems.refresh();
    } else {
      cartItems.add(CartItem(product: product, quantity: quantity));
    }

    Get.snackbar(
      'Added to Cart',
      '$quantity x ${product.title} added successfully',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: const Color(0xFF172554),
      colorText: Colors.white,
    );
  }

  void increaseQuantity(CartItem item) {
    item.quantity++;
    cartItems.refresh();
  }

  void decreaseQuantity(CartItem item) {
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      cartItems.remove(item);
    }
    cartItems.refresh();
  }

  void removeItem(CartItem item) => cartItems.remove(item);

  void clearCart() => cartItems.clear();

  Future<void> checkout() async {
    if (cartItems.isEmpty) return;

    isCheckingOut.value = true;

    try {
      final data = await _service.submitCart(
        userId: userId,
        items: cartItems.toList(),
      );

      debugPrint('CART API RESPONSE: $data');

      clearCart();
      Get.back();

      Get.snackbar(
        'Order Submitted Successfully! ',
        'Your order has been placed successfully.!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } on DioException catch (e) {
      debugPrint('CHECKOUT ERROR: ${e.response?.data ?? e.message}');

      Get.snackbar(
        'Checkout Failed',
        e.response?.data?['message']?.toString() ??
            e.message ??
            'Please try again',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint('CHECKOUT ERROR: $e');

      Get.snackbar(
        'Error',
        'Something went wrong',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isCheckingOut.value = false;
    }
  }
}
