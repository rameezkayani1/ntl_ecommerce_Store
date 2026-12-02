import 'package:dio/dio.dart';
import 'package:ntl_store/Model/Auth_Model.dart';
import 'package:ntl_store/Model/Product_detail.dart';
import 'package:ntl_store/Model/cart_Item.dart';
import 'package:ntl_store/Model/category_model.dart';
import 'package:ntl_store/Model/product_list.dart';
import 'package:ntl_store/Screens/Home_screen.dart'; // must contain ProductListResponse

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:ntl_store/Model/Auth_Model.dart';
import 'package:ntl_store/Services/token_storage.dart';

// keep your other model imports here (Product_detail, cart_Item, etc.)

class ApiClient {
  ApiClient._();

  static const String _baseUrl = 'https://dummyjson.com';

  static final Dio dio = _createDio();

  // Separate Dio for refresh, so it doesn't trigger the interceptor again
  static final Dio _refreshDio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      headers: {'Content-Type': 'application/json'},
    ),
  );

  static bool _isAuthRoute(String path) =>
      path.contains('/auth/login') || path.contains('/auth/refresh');

  static Dio _createDio() {
    final d = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    d.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (!_isAuthRoute(options.path)) {
            final token = await TokenStorage.getAccessToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final req = error.requestOptions;
          final is401 = error.response?.statusCode == 401;
          final alreadyRetried = req.extra['retried'] == true;

          if (is401 && !_isAuthRoute(req.path) && !alreadyRetried) {
            final refreshed = await _refreshTokens();

            if (refreshed) {
              final newToken = await TokenStorage.getAccessToken();
              req.headers['Authorization'] = 'Bearer $newToken';
              req.extra['retried'] = true;
              try {
                final retry = await d.fetch(req);
                return handler.resolve(retry);
              } on DioException catch (e) {
                return handler.next(e);
              }
            } else {
              Get.offAllNamed('/login');
            }
          }
          handler.next(error);
        },
      ),
    );

    return d;
  }

  static Future<bool> _refreshTokens() async {
    try {
      final refreshToken = await TokenStorage.getRefreshToken();
      if (refreshToken == null) return false;

      final res = await _refreshDio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken, 'expiresInMins': 30},
      );

      await TokenStorage.saveTokens(
        accessToken: res.data['accessToken'],
        refreshToken: res.data['refreshToken'],
      );
      return true;
    } catch (_) {
      await TokenStorage.clearTokens();
      return false;
    }
  }

  static String errorMessage(
    DioException e, {
    String fallback = 'Something went wrong',
  }) {
    final data = e.response?.data;
    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }
    return e.message ?? fallback;
  }
}

class AuthService {
  Future<AuthModel> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/auth/login',
        data: {'username': username, 'password': password, 'expiresInMins': 30},
      );
      return AuthModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(
        ApiClient.errorMessage(e, fallback: 'Login failed. Please try again.'),
      );
    }
  }

  Future<AuthModel> getMe() async {
    try {
      final response = await ApiClient.dio.get('/auth/me');
      return AuthModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(
        ApiClient.errorMessage(e, fallback: 'Failed to load user.'),
      );
    }
  }
}
// // ==========================================
// // API CLIENT (shared Dio instance)
// // ==========================================

// class ApiClient {
//   ApiClient._();

//   static final Dio dio = Dio(
//     BaseOptions(
//       baseUrl: 'https://dummyjson.com',
//       connectTimeout: const Duration(seconds: 15),
//       receiveTimeout: const Duration(seconds: 15),
//       headers: {'Content-Type': 'application/json'},
//     ),
//   );

//   /// Pulls a readable message out of a DioException.
//   static String errorMessage(
//     DioException e, {
//     String fallback = 'Something went wrong',
//   }) {
//     final data = e.response?.data;
//     if (data is Map && data['message'] != null) {
//       return data['message'].toString();
//     }
//     return e.message ?? fallback;
//   }
// }

// // ==========================================
// // AUTH SERVICE
// // ==========================================

// class AuthService {
//   Future<AuthModel> login({
//     required String username,
//     required String password,
//   }) async {
//     try {
//       final response = await ApiClient.dio.post(
//         '/auth/login',
//         data: {'username': username, 'password': password, 'expiresInMins': 30},
//       );

//       return AuthModel.fromJson(response.data);
//     } on DioException catch (e) {
//       throw Exception(
//         ApiClient.errorMessage(e, fallback: 'Login failed. Please try again.'),
//       );
//     }
//   }
// }

// ==========================================
// PRODUCT SERVICE
// ==========================================

class ProductService {
  Future<ProductListResponse> fetchProducts({
    required int limit,
    required int skip,
    required String category,
  }) async {
    final response = await ApiClient.dio.get(
      '/products',
      queryParameters: {'limit': limit, 'skip': skip},
    );

    return ProductListResponse.fromJson(response.data);
  }

  /// GET /products/{id}
  Future<ProductDetailModel> fetchProductDetail(int id) async {
    final response = await ApiClient.dio.get('/products/$id');
    return ProductDetailModel.fromJson(response.data);
  }
}
// class ProductService {
//   Future<ProductListResponse> fetchProducts({
//     required int limit,
//     required int skip,
//   }) async {
//     final response = await ApiClient.dio.get(
//       '/products',
//       queryParameters: {'limit': limit, 'skip': skip},
//     );

//     return ProductListResponse.fromJson(response.data);
//   }
// }

// ==========================================
// CART SERVICE
// ==========================================

class CartService {
  Future<dynamic> submitCart({
    required int userId,
    required List<CartItem> items,
  }) async {
    final response = await ApiClient.dio.post(
      '/carts/add',
      data: {
        'userId': userId,
        'products': items.map((item) => item.toApiJson()).toList(),
      },
    );

    return response.data;
  }
}

// ==========================================
// CATEGORY SERVICE
// ==========================================

class CategoryService {
  Future<List<CategoryModel>> fetchCategories() async {
    // 1) category list  2) one thumbnail per category (all products, 2 fields only)
    final results = await Future.wait([
      ApiClient.dio.get('/products/categories'),
      ApiClient.dio.get(
        '/products',
        queryParameters: {'limit': 0, 'select': 'category,thumbnail'},
      ),
    ]);

    final images = <String, String>{};
    final products = (results[1].data['products'] as List<dynamic>? ?? []);
    for (final item in products) {
      final category = item['category'];
      final thumbnail = item['thumbnail'];
      if (category is String &&
          thumbnail is String &&
          !images.containsKey(category)) {
        images[category] = thumbnail;
      }
    }

    return (results[0].data as List<dynamic>)
        .map(
          (json) => CategoryModel.fromJson(
            json as Map<String, dynamic>,
            imageUrl: images[json['slug']] ?? '',
          ),
        )
        .toList();
  }
}
