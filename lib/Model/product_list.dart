import 'product_model.dart';

/// Wraps the paginated response of GET /products
class ProductListResponse {
  final List<ProductModel> products;
  final int total;

  ProductListResponse({required this.products, required this.total});

  factory ProductListResponse.fromJson(Map<String, dynamic> json) {
    final list = (json['products'] as List<dynamic>? ?? [])
        .map((item) => ProductModel.fromJson(item))
        .toList();

    return ProductListResponse(
      products: list,
      total: json['total'] ?? list.length,
    );
  }
}
