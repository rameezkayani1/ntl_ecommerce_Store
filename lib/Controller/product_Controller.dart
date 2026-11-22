import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:ntl_store/Model/product_model.dart';
import 'package:ntl_store/Services/Auth_services.dart';

class ProductController extends GetxController {
  final ProductService _service = ProductService();

  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;

  final int limit = 20;
  int skip = 0;
  int total = 0;

  bool get hasMore => products.length < total;

  List<ProductModel> get filteredProducts {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return products;

    return products.where((product) {
      return product.title.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
  }

  Future<void> fetchProducts({bool loadMore = false}) async {
    if (isLoading.value || isLoadingMore.value) return;

    if (loadMore) {
      if (!hasMore) return;
      isLoadingMore.value = true;
    } else {
      isLoading.value = true;
      errorMessage.value = '';
      skip = 0;
    }

    try {
      final result = await _service.fetchProducts(
        limit: limit,
        skip: loadMore ? skip : 0,
        category: '',
      );

      if (loadMore) {
        products.addAll(result.products);
      } else {
        products.assignAll(result.products);
      }

      total = result.total;
      skip = products.length;
    } on DioException catch (e) {
      final data = e.response?.data;
      errorMessage.value = data is Map
          ? data['message']?.toString() ?? e.message ?? 'API Error'
          : e.message ?? 'Network Error';
    } catch (e) {
      errorMessage.value = 'Something went wrong: $e';
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> refreshProducts() async {
    if (isLoading.value || isLoadingMore.value) return;
    await fetchProducts();
  }

  void searchProducts(String value) => searchQuery.value = value;

  Future<void> loadMoreProducts() async {
    if (!isLoading.value && !isLoadingMore.value && hasMore) {
      await fetchProducts(loadMore: true);
    }
  }
}
