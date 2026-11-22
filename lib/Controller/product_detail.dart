import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:ntl_store/Model/Product_detail.dart';
import 'package:ntl_store/Services/Auth_services.dart';

class ProductDetailController extends GetxController {
  final int productId;

  ProductDetailController(this.productId);

  final ProductService _service = ProductService();

  final Rxn<ProductDetailModel> product = Rxn<ProductDetailModel>();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxInt currentImage = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDetail();
  }

  Future<void> fetchDetail() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      product.value = await _service.fetchProductDetail(productId);
    } on DioException catch (e) {
      final data = e.response?.data;
      errorMessage.value = data is Map
          ? data['message']?.toString() ?? e.message ?? 'API Error'
          : e.message ?? 'Network Error';
    } catch (e) {
      errorMessage.value = 'Something went wrong: $e';
    } finally {
      isLoading.value = false;
    }
  }
}
