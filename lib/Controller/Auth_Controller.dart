import 'package:get/get.dart';
import 'package:ntl_store/Model/Auth_Model.dart';
import 'package:ntl_store/Screens/Home_screen.dart';
import 'package:ntl_store/Services/Auth_services.dart';
import 'package:ntl_store/Services/token_storage.dart';
import 'package:ntl_store/main.dart';

class AuthController extends GetxController {
  final AuthService authService = AuthService();

  final RxBool isLoading = false.obs;
  final Rxn<AuthModel> user = Rxn<AuthModel>();

  // Future<void> login({
  //   required String username,
  //   required String password,
  // }) async {
  //   if (username.trim().isEmpty || password.isEmpty) {
  //     Get.snackbar('Required', 'Please enter username and password');
  //     return;
  //   }

  //   try {
  //     isLoading.value = true;

  //     final result = await _authService.login(
  //       username: username.trim(),
  //       password: password,
  //     );

  //     await TokenStorage.saveTokens(
  //       accessToken: result.accessToken,
  //       refreshToken: result.refreshToken,
  //     );

  //     user.value = result;

  //     Get.snackbar('Success', 'Welcome ${result.firstName}!');

  //     // Navigate to your home page here.
  //     Get.offAllNamed('/home');
  //   } catch (e) {
  //     Get.snackbar(
  //       'Login Failed',
  //       e.toString().replaceFirst('Exception: ', ''),
  //     );
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }
  Future<void> login({
    required String username,
    required String password,
  }) async {
    try {
      isLoading.value = true;

      final response = await authService.login(
        username: username,
        password: password,
      );

      print('LOGIN SUCCESS');
      print('Username: ${response.username}');
      print('Email: ${response.email}');
      print('First Name: ${response.firstName}');
      print('Last Name: ${response.lastName}');
      print('User ID: ${response.id}');

      Get.snackbar(
        'Success',
        'Login successful!',
        snackPosition: SnackPosition.BOTTOM,
      );

      // Navigate to HomePage
      Get.offAll(() => const HomePage());
    } catch (e, stackTrace) {
      print('LOGIN FAILED!');
      print('Reason: $e');
      print('Stack Trace: $stackTrace');

      Get.snackbar(
        'Login Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await TokenStorage.clearTokens();
    user.value = null;
    Get.offAllNamed('/login');
  }
}
