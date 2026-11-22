import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:ntl_store/Model/category_model.dart';
import 'package:ntl_store/Services/Auth_services.dart'; // must contain CategoryService

class CategoryController extends GetxController {
  final CategoryService _service = CategoryService();

  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
  }

  Future<void> fetchCategories() async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      categories.assignAll(await _service.fetchCategories());
    } on DioException catch (e) {
      errorMessage.value = e.message ?? 'Failed to load categories';
    } catch (e) {
      errorMessage.value = 'Something went wrong: $e';
    } finally {
      isLoading.value = false;
    }
  }
}
