import 'package:get/get.dart';
import 'package:ntl_store/Model/Auth_Model.dart';
import 'package:ntl_store/Screens/Home_screen.dart';
import 'package:ntl_store/Services/Auth_services.dart';
import 'package:ntl_store/Services/token_storage.dart';

class AuthController extends GetxController {
  final AuthService authService = AuthService();

  final RxBool isLoading = false.obs;
  final Rxn<AuthModel> user = Rxn<AuthModel>();

  Future<void> login({
    required String username,
    required String password,
  }) async {
    if (username.trim().isEmpty || password.isEmpty) {
      Get.snackbar('Required', 'Please enter username and password');
      return;
    }

    try {
      isLoading.value = true;

      final response = await authService.login(
        username: username.trim(),
        password: password,
      );

      await TokenStorage.saveTokens(
        accessToken: response.accessToken ?? '',
        refreshToken: response.refreshToken ?? '',
      );

      user.value = response;

      Get.snackbar(
        'Success',
        'Welcome ${response.firstName}!',
        snackPosition: SnackPosition.BOTTOM,
      );

      Get.offAll(() => const HomePage());
    } catch (e) {
      Get.snackbar(
        'Login Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> checkAuth() async {
    final token = await TokenStorage.getAccessToken();
    if (token == null || token.isEmpty) {
      Get.offAllNamed('/login');
      return;
    }
    try {
      user.value = await authService.getMe();
      Get.offAll(() => const HomePage());
    } catch (_) {
      await logout();
    }
  }

  Future<void> logout() async {
    await TokenStorage.clearTokens();
    user.value = null;
    Get.offAllNamed('/login');
  }
}
