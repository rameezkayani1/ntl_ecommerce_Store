import 'product_model.dart';

class CartItem {
  final ProductModel product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  /// Payload format expected by POST /carts/add
  Map<String, dynamic> toApiJson() => {'id': product.id, 'quantity': quantity};
}
