import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ntl_store/Controller/Auth_Controller.dart';
import 'package:ntl_store/Controller/cart_Controller.dart';
import 'package:ntl_store/Controller/product_Controller.dart';
import 'package:ntl_store/Screens/cart.dart';
import 'package:ntl_store/Screens/product.dart'; // ProductCard (change path if your class is elsewhere)
import 'package:ntl_store/Screens/product_details.dart';
import 'package:ntl_store/Screens/profil_order.dart' hide OrdersPage;
import 'package:ntl_store/Screens/profle.dart'; // ProductDetailPage

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final ProductController controller;
  late final CartController cartController;

  final ScrollController scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    controller = Get.isRegistered<ProductController>()
        ? Get.find<ProductController>()
        : Get.put(ProductController());

    cartController = Get.isRegistered<CartController>()
        ? Get.find<CartController>()
        : Get.put(CartController());

    scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;

    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 250) {
      controller.loadMoreProducts();
    }
  }

  @override
  void dispose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      // appBar: AppBar(
      //   backgroundColor: const Color(0xFF172554),
      //   foregroundColor: Colors.white,
      //   elevation: 0,
      //   centerTitle: true,
      //   leading: IconButton(
      //     onPressed: () {
      //       Get.defaultDialog(
      //         title: 'Logout',
      //         middleText: 'Are you sure you want to logout?',
      //         textCancel: 'Cancel',
      //         textConfirm: 'Logout',
      //         confirmTextColor: Colors.white,
      //         buttonColor: const Color(0xFF172554),
      //         onConfirm: () async {
      //           Get.back(); // close dialog
      //           await Get.find<AuthController>().logout();
      //         },
      //       );
      //     },
      //     icon: const Icon(Icons.logout, size: 27),
      //     tooltip: 'Logout',
      //   ),
      //   title: const Text(
      //     'NTL Store',
      //     style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
      //   ),
      //   actions: [
      //     // CART ICON WITH BADGE
      //     Obx(() {
      //       return Stack(
      //         clipBehavior: Clip.none,
      //         children: [
      //           IconButton(
      //             onPressed: () => Get.to(() => CartPage()),
      //             icon: const Icon(Icons.shopping_cart_outlined, size: 27),
      //           ),
      //           if (cartController.totalItems > 0)
      //             Positioned(
      //               right: 3,
      //               top: 3,
      //               child: Container(
      //                 padding: const EdgeInsets.all(4),
      //                 decoration: const BoxDecoration(
      //                   color: Colors.red,
      //                   shape: BoxShape.circle,
      //                 ),
      //                 child: Text(
      //                   '${cartController.totalItems}',
      //                   style: const TextStyle(
      //                     fontSize: 10,
      //                     color: Colors.white,
      //                     fontWeight: FontWeight.bold,
      //                   ),
      //                 ),
      //               ),
      //             ),
      //         ],
      //       );
      //     }),
      //     const SizedBox(width: 8),
      //   ],
      // ),

      appBar: AppBar(
        backgroundColor: const Color(0xFF172554),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,

        // LOGOUT BUTTON (LEFT)
        leading: IconButton(
          onPressed: () {
            Get.defaultDialog(
              title: 'Logout',
              middleText: 'Are you sure you want to logout?',
              textCancel: 'Cancel',
              textConfirm: 'Logout',
              confirmTextColor: Colors.white,
              buttonColor: const Color(0xFF172554),
              onConfirm: () async {
                Get.back();
                await Get.find<AuthController>().logout();
              },
            );
          },
          icon: const Icon(Icons.logout, size: 27),
          tooltip: 'Logout',
        ),

        // APP TITLE
        title: const Text(
          'NTL Store',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),

        actions: [
          // PROFILE / MY ORDERS BUTTON

          // CART ICON WITH BADGE
          Obx(() {
            return Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  onPressed: () => Get.to(() => CartPage()),
                  icon: const Icon(Icons.shopping_cart_outlined, size: 27),
                  tooltip: 'Cart',
                ),

                if (cartController.totalItems > 0)
                  Positioned(
                    right: 3,
                    top: 3,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${cartController.totalItems}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          }),
          IconButton(
            onPressed: () {
              Get.to(() => OrdersPage());
            },
            icon: const Icon(Icons.person_outline, size: 27),
            tooltip: 'My Orders',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: controller.searchProducts,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: () {
                    searchController.clear();
                    controller.searchProducts('');
                  },
                  icon: const Icon(Icons.close),
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // PRODUCTS
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.products.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.errorMessage.value.isNotEmpty &&
                  controller.products.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 50,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 12),
                      Text(controller.errorMessage.value),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => controller.fetchProducts(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              final productList = controller.filteredProducts;

              if (productList.isEmpty) {
                return const Center(child: Text('No products found'));
              }

              final width = MediaQuery.of(context).size.width;
              final crossAxisCount = width > 900 ? 4 : (width > 600 ? 3 : 2);

              return RefreshIndicator(
                onRefresh: controller.refreshProducts,
                child: CustomScrollView(
                  controller: scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      sliver: SliverGrid(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final product = productList[index];

                          // Tapping a card opens the product detail page
                          return GestureDetector(
                            onTap: () => Get.to(
                              () => ProductDetailPage(productId: product.id),
                            ),
                            child: ProductCard(product: product),
                          );
                        }, childCount: productList.length),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.58,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Obx(() {
                        if (controller.isLoadingMore.value) {
                          return const Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        return const SizedBox(height: 20);
                      }),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// // import 'package:flutter/material.dart';
// // import 'package:get/get.dart';
// // import 'package:dio/dio.dart';

// // // ==========================================
// // // PRODUCT MODEL
// // // ==========================================

// // class ProductModel {
// //   final int id;
// //   final String title;
// //   final String description;
// //   final double price;
// //   final double rating;
// //   final String category;
// //   final String thumbnail;
// //   final int stock;
// //   final String brand;

// //   ProductModel({
// //     required this.id,
// //     required this.title,
// //     required this.description,
// //     required this.price,
// //     required this.rating,
// //     required this.category,
// //     required this.thumbnail,
// //     required this.stock,
// //     required this.brand,
// //   });

// //   factory ProductModel.fromJson(Map<String, dynamic> json) {
// //     return ProductModel(
// //       id: json['id'] ?? 0,
// //       title: json['title'] ?? '',
// //       description: json['description'] ?? '',
// //       price: (json['price'] as num? ?? 0).toDouble(),
// //       rating: (json['rating'] as num? ?? 0).toDouble(),
// //       category: json['category'] ?? '',
// //       thumbnail: json['thumbnail'] ?? '',
// //       stock: json['stock'] ?? 0,
// //       brand: json['brand'] ?? 'Unknown',
// //     );
// //   }
// // }

// // // ==========================================
// // // PRODUCT CONTROLLER
// // // ==========================================

// // class ProductController extends GetxController {
// //   final Dio dio = Dio(
// //     BaseOptions(
// //       baseUrl: 'https://dummyjson.com',
// //       connectTimeout: const Duration(seconds: 15),
// //       receiveTimeout: const Duration(seconds: 15),
// //     ),
// //   );

// //   RxList<ProductModel> products = <ProductModel>[].obs;

// //   RxBool isLoading = false.obs;
// //   RxString errorMessage = ''.obs;

// //   final int limit = 20;

// //   int skip = 0;
// //   int total = 0;

// //   bool get hasMore => products.length < total;

// //   @override
// //   void onInit() {
// //     super.onInit();
// //     fetchProducts();
// //   }

// //   Future<void> fetchProducts({bool loadMore = false}) async {
// //     if (isLoading.value) return;

// //     if (loadMore && !hasMore) return;

// //     isLoading.value = true;
// //     errorMessage.value = '';

// //     try {
// //       final response = await dio.get(
// //         '/products',
// //         queryParameters: {'limit': limit, 'skip': loadMore ? skip : 0},
// //       );

// //       final data = response.data;

// //       final List<dynamic> productList = data['products'];

// //       final newProducts = productList.map((item) {
// //         return ProductModel.fromJson(Map<String, dynamic>.from(item));
// //       }).toList();

// //       total = data['total'] ?? 0;

// //       if (loadMore) {
// //         products.addAll(newProducts);
// //       } else {
// //         products.assignAll(newProducts);
// //       }

// //       skip = products.length;

// //       print('PRODUCTS LOADED: ${products.length}');
// //       print('TOTAL PRODUCTS: $total');
// //     } on DioException catch (e) {
// //       errorMessage.value = e.response?.data is Map
// //           ? e.response?.data['message']?.toString() ?? e.message ?? 'API Error'
// //           : e.message ?? 'Network Error';

// //       print('PRODUCT API ERROR: ${e.message}');
// //       print('SERVER RESPONSE: ${e.response?.data}');
// //     } catch (e) {
// //       errorMessage.value = e.toString();
// //       print('ERROR: $e');
// //     } finally {
// //       isLoading.value = false;
// //     }
// //   }

// //   void loadMoreProducts() {
// //     if (!isLoading.value && hasMore) {
// //       fetchProducts(loadMore: true);
// //     }
// //   }
// // }

// // // ==========================================
// // // HOMEPAGE
// // // ==========================================

// // class HomePage extends StatefulWidget {
// //   const HomePage({super.key});

// //   @override
// //   State<HomePage> createState() => _HomePageState();
// // }

// // class _HomePageState extends State<HomePage> {
// //   late ProductController controller;

// //   final ScrollController scrollController = ScrollController();

// //   @override
// //   void initState() {
// //     super.initState();

// //     if (Get.isRegistered<ProductController>()) {
// //       controller = Get.find<ProductController>();
// //     } else {
// //       controller = Get.put(ProductController());
// //     }

// //     scrollController.addListener(scrollListener);
// //   }

// //   void scrollListener() {
// //     if (scrollController.position.pixels >=
// //         scrollController.position.maxScrollExtent - 200) {
// //       controller.loadMoreProducts();
// //     }
// //   }

// //   @override
// //   void dispose() {
// //     scrollController.removeListener(scrollListener);
// //     scrollController.dispose();
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: const Color(0xFFF6F7FB),

// //       appBar: AppBar(
// //         backgroundColor: const Color(0xFF172554),
// //         foregroundColor: Colors.white,
// //         title: const Text(
// //           'NTL Store',
// //           style: TextStyle(fontWeight: FontWeight.bold),
// //         ),
// //         actions: [
// //           IconButton(
// //             onPressed: () {},
// //             icon: const Icon(Icons.shopping_cart_outlined),
// //           ),
// //         ],
// //       ),

// //       body: Obx(() {
// //         if (controller.products.isEmpty && controller.isLoading.value) {
// //           return const Center(child: CircularProgressIndicator());
// //         }

// //         if (controller.products.isEmpty && controller.errorMessage.isNotEmpty) {
// //           return Center(
// //             child: Column(
// //               mainAxisAlignment: MainAxisAlignment.center,
// //               children: [
// //                 const Icon(Icons.error_outline, size: 50, color: Colors.red),
// //                 const SizedBox(height: 12),
// //                 const Text('Failed to load products'),
// //                 const SizedBox(height: 8),
// //                 Text(controller.errorMessage.value),
// //                 const SizedBox(height: 15),
// //                 ElevatedButton(
// //                   onPressed: () => controller.fetchProducts(),
// //                   child: const Text('Retry'),
// //                 ),
// //               ],
// //             ),
// //           );
// //         }

// //         return RefreshIndicator(
// //           onRefresh: () => controller.fetchProducts(),
// //           child: CustomScrollView(
// //             controller: scrollController,
// //             physics: const AlwaysScrollableScrollPhysics(),
// //             slivers: [
// //               // HEADER
// //               SliverToBoxAdapter(
// //                 child: Padding(
// //                   padding: const EdgeInsets.all(16),
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       const Text(
// //                         'Discover Products',
// //                         style: TextStyle(
// //                           fontSize: 24,
// //                           fontWeight: FontWeight.bold,
// //                           color: Color(0xFF172554),
// //                         ),
// //                       ),
// //                       const SizedBox(height: 5),
// //                       Text(
// //                         '${controller.total} products available',
// //                         style: const TextStyle(color: Colors.grey),
// //                       ),
// //                       const SizedBox(height: 15),
// //                     ],
// //                   ),
// //                 ),
// //               ),

// //               // PRODUCT GRID
// //               SliverPadding(
// //                 padding: const EdgeInsets.symmetric(horizontal: 12),
// //                 sliver: SliverLayoutBuilder(
// //                   builder: (context, constraints) {
// //                     final width = constraints.crossAxisExtent;

// //                     final count = width > 900
// //                         ? 4
// //                         : width > 600
// //                         ? 3
// //                         : 2;

// //                     return SliverGrid(
// //                       delegate: SliverChildBuilderDelegate((context, index) {
// //                         final product = controller.products[index];

// //                         return ProductCard(product: product);
// //                       }, childCount: controller.products.length),
// //                       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
// //                         crossAxisCount: count,
// //                         crossAxisSpacing: 12,
// //                         mainAxisSpacing: 12,
// //                         childAspectRatio: 0.67,
// //                       ),
// //                     );
// //                   },
// //                 ),
// //               ),

// //               // PAGINATION LOADER
// //               if (controller.isLoading.value)
// //                 const SliverToBoxAdapter(
// //                   child: Padding(
// //                     padding: EdgeInsets.all(20),
// //                     child: Center(child: CircularProgressIndicator()),
// //                   ),
// //                 ),

// //               // PAGINATION ERROR
// //               if (controller.errorMessage.isNotEmpty &&
// //                   controller.products.isNotEmpty)
// //                 SliverToBoxAdapter(
// //                   child: Padding(
// //                     padding: const EdgeInsets.all(15),
// //                     child: Center(
// //                       child: TextButton(
// //                         onPressed: controller.loadMoreProducts,
// //                         child: const Text('Retry loading products'),
// //                       ),
// //                     ),
// //                   ),
// //                 ),

// //               // END MESSAGE
// //               if (!controller.hasMore && controller.products.isNotEmpty)
// //                 const SliverToBoxAdapter(
// //                   child: Padding(
// //                     padding: EdgeInsets.all(20),
// //                     child: Center(child: Text('No more products')),
// //                   ),
// //                 ),
// //             ],
// //           ),
// //         );
// //       }),
// //     );
// //   }
// // }

// // // ==========================================
// // // PRODUCT CARD
// // // ==========================================

// // class ProductCard extends StatelessWidget {
// //   final ProductModel product;

// //   const ProductCard({super.key, required this.product});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(16),
// //       ),
// //       clipBehavior: Clip.antiAlias,
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // PRODUCT IMAGE
// //           Expanded(
// //             child: Container(
// //               width: double.infinity,
// //               color: const Color(0xFFF1F3F8),
// //               child: Image.network(
// //                 product.thumbnail,
// //                 fit: BoxFit.contain,
// //                 errorBuilder: (context, error, stackTrace) {
// //                   return const Icon(
// //                     Icons.image_not_supported_outlined,
// //                     size: 40,
// //                     color: Colors.grey,
// //                   );
// //                 },
// //               ),
// //             ),
// //           ),

// //           // PRODUCT DETAILS
// //           Padding(
// //             padding: const EdgeInsets.all(10),
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   product.category,
// //                   maxLines: 1,
// //                   overflow: TextOverflow.ellipsis,
// //                   style: const TextStyle(color: Colors.grey, fontSize: 11),
// //                 ),

// //                 const SizedBox(height: 5),

// //                 Text(
// //                   product.title,
// //                   maxLines: 2,
// //                   overflow: TextOverflow.ellipsis,
// //                   style: const TextStyle(
// //                     fontSize: 14,
// //                     fontWeight: FontWeight.bold,
// //                   ),
// //                 ),

// //                 const SizedBox(height: 8),

// //                 Row(
// //                   children: [
// //                     const Icon(Icons.star, color: Colors.orange, size: 15),
// //                     const SizedBox(width: 4),
// //                     Text(
// //                       product.rating.toString(),
// //                       style: const TextStyle(fontSize: 12),
// //                     ),
// //                   ],
// //                 ),

// //                 const SizedBox(height: 8),

// //                 Text(
// //                   '\$${product.price.toStringAsFixed(2)}',
// //                   style: const TextStyle(
// //                     color: Color(0xFF172554),
// //                     fontSize: 17,
// //                     fontWeight: FontWeight.bold,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:dio/dio.dart';

// // ==========================================
// // PRODUCT MODEL
// // ==========================================

// class ProductModel {
//   final int id;
//   final String title;
//   final String description;
//   final double price;
//   final double rating;
//   final String category;
//   final String thumbnail;
//   final int stock;
//   final String brand;

//   ProductModel({
//     required this.id,
//     required this.title,
//     required this.description,
//     required this.price,
//     required this.rating,
//     required this.category,
//     required this.thumbnail,
//     required this.stock,
//     required this.brand,
//   });

//   factory ProductModel.fromJson(Map<String, dynamic> json) {
//     return ProductModel(
//       id: json['id'] ?? 0,
//       title: json['title'] ?? '',
//       description: json['description'] ?? '',
//       price: (json['price'] ?? 0).toDouble(),
//       rating: (json['rating'] ?? 0).toDouble(),
//       category: json['category'] ?? '',
//       thumbnail: json['thumbnail'] ?? '',
//       stock: json['stock'] ?? 0,
//       brand: json['brand'] ?? '',
//     );
//   }
// }

// // ==========================================
// // PRODUCT CONTROLLER
// // ==========================================

// class ProductController extends GetxController {
//   final Dio dio = Dio(BaseOptions(baseUrl: 'https://dummyjson.com'));

//   final RxList<ProductModel> products = <ProductModel>[].obs;
//   final RxBool isLoading = false.obs;
//   final RxBool isLoadingMore = false.obs;
//   final RxString errorMessage = ''.obs;
//   final RxString searchQuery = ''.obs;

//   int limit = 20;
//   int skip = 0;
//   int total = 0;

//   bool get hasMore => products.length < total;

//   List<ProductModel> get filteredProducts {
//     if (searchQuery.value.trim().isEmpty) return products;

//     return products.where((product) {
//       return product.title.toLowerCase().contains(
//             searchQuery.value.toLowerCase(),
//           ) ||
//           product.category.toLowerCase().contains(
//             searchQuery.value.toLowerCase(),
//           );
//     }).toList();
//   }

//   @override
//   void onInit() {
//     super.onInit();
//     fetchProducts();
//   }

//   Future<void> fetchProducts({bool loadMore = false}) async {
//     if (isLoading.value || isLoadingMore.value) return;

//     if (loadMore) {
//       if (!hasMore) return;
//       isLoadingMore.value = true;
//     } else {
//       isLoading.value = true;
//       errorMessage.value = '';
//       skip = 0;
//     }

//     try {
//       final response = await dio.get(
//         '/products',
//         queryParameters: {'limit': limit, 'skip': loadMore ? skip : 0},
//       );

//       final data = response.data;
//       final List<dynamic> productList = data['products'];

//       final newProducts = productList
//           .map((item) => ProductModel.fromJson(item))
//           .toList();

//       if (loadMore) {
//         products.addAll(newProducts);
//       } else {
//         products.assignAll(newProducts);
//       }

//       total = data['total'] ?? products.length;
//       skip = products.length;
//     } on DioException catch (e) {
//       final data = e.response?.data;
//       errorMessage.value = data is Map
//           ? data['message']?.toString() ?? e.message ?? 'API Error'
//           : e.message ?? 'Network Error';
//     } catch (e) {
//       errorMessage.value = 'Something went wrong: $e';
//     } finally {
//       isLoading.value = false;
//       isLoadingMore.value = false;
//     }
//   }

//   Future<void> refreshProducts() async {
//     if (isLoading.value || isLoadingMore.value) return;
//     await fetchProducts();
//   }

//   void searchProducts(String value) {
//     searchQuery.value = value;
//   }

//   Future<void> loadMoreProducts() async {
//     if (!isLoading.value && !isLoadingMore.value && hasMore) {
//       await fetchProducts(loadMore: true);
//     }
//   }
// }

// // ==========================================
// // CART ITEM MODEL
// // ==========================================

// class CartItem {
//   final ProductModel product;
//   int quantity;

//   CartItem({required this.product, this.quantity = 1});
// }

// // ==========================================
// // CART CONTROLLER
// // ==========================================

// class CartController extends GetxController {
//   final Dio dio = Dio(BaseOptions(baseUrl: 'https://dummyjson.com'));

//   final RxList<CartItem> cartItems = <CartItem>[].obs;
//   final RxBool isCheckingOut = false.obs;

//   // Demo user ID. Replace with your logged-in user's ID.
//   final int userId = 1;

//   int get totalItems {
//     return cartItems.fold(0, (sum, item) => sum + item.quantity);
//   }

//   double get subtotal {
//     return cartItems.fold(
//       0,
//       (sum, item) => sum + (item.product.price * item.quantity),
//     );
//   }

//   // ADD PRODUCT
//   void addToCart(ProductModel product) {
//     final index = cartItems.indexWhere((item) => item.product.id == product.id);

//     if (index >= 0) {
//       cartItems[index].quantity++;
//       cartItems.refresh();
//     } else {
//       cartItems.add(CartItem(product: product));
//     }

//     Get.snackbar(
//       'Added to Cart',
//       '${product.title} added successfully',
//       snackPosition: SnackPosition.BOTTOM,
//       duration: const Duration(seconds: 2),
//       backgroundColor: const Color(0xFF172554),
//       colorText: Colors.white,
//     );
//   }

//   // INCREASE QUANTITY
//   void increaseQuantity(CartItem item) {
//     item.quantity++;
//     cartItems.refresh();
//   }

//   // DECREASE QUANTITY
//   void decreaseQuantity(CartItem item) {
//     if (item.quantity > 1) {
//       item.quantity--;
//     } else {
//       cartItems.remove(item);
//     }

//     cartItems.refresh();
//   }

//   // REMOVE PRODUCT
//   void removeItem(CartItem item) {
//     cartItems.remove(item);
//   }

//   // CLEAR CART
//   void clearCart() {
//     cartItems.clear();
//   }

//   // CHECKOUT USING DUMMYJSON API
//   Future<void> checkout() async {
//     if (cartItems.isEmpty) return;

//     isCheckingOut.value = true;

//     try {
//       final response = await dio.post(
//         '/carts/add',
//         data: {
//           'userId': userId,
//           'products': cartItems.map((item) {
//             return {'id': item.product.id, 'quantity': item.quantity};
//           }).toList(),
//         },
//       );

//       debugPrint('CART API RESPONSE: ${response.data}');

//       clearCart();

//       Get.back();

//       Get.snackbar(
//         'Order Submitted',
//         'Demo cart created successfully!',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.green,
//         colorText: Colors.white,
//       );
//     } on DioException catch (e) {
//       debugPrint('CHECKOUT ERROR: ${e.response?.data ?? e.message}');

//       Get.snackbar(
//         'Checkout Failed',
//         e.response?.data?['message']?.toString() ??
//             e.message ??
//             'Please try again',
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     } catch (e) {
//       debugPrint('CHECKOUT ERROR: $e');

//       Get.snackbar(
//         'Error',
//         'Something went wrong',
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     } finally {
//       isCheckingOut.value = false;
//     }
//   }
// }

// // ==========================================
// // HOME PAGE
// // ==========================================

// class HomePage extends StatefulWidget {
//   const HomePage({super.key});

//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage> {
//   late ProductController controller;
//   late CartController cartController;

//   final ScrollController scrollController = ScrollController();
//   final TextEditingController searchController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();

//     controller = Get.isRegistered<ProductController>()
//         ? Get.find<ProductController>()
//         : Get.put(ProductController());

//     cartController = Get.isRegistered<CartController>()
//         ? Get.find<CartController>()
//         : Get.put(CartController());

//     scrollController.addListener(() {
//       if (scrollController.position.pixels >=
//           scrollController.position.maxScrollExtent - 250) {
//         controller.loadMoreProducts();
//       }
//     });
//   }

//   @override
//   void dispose() {
//     scrollController.dispose();
//     searchController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF6F7FB),

//       appBar: AppBar(
//         backgroundColor: const Color(0xFF172554),
//         foregroundColor: Colors.white,
//         elevation: 0,

//         title: const Text(
//           'NTL Store',
//           style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
//         ),

//         actions: [
//           // CART ICON WITH BADGE
//           Obx(() {
//             return Stack(
//               clipBehavior: Clip.none,
//               children: [
//                 IconButton(
//                   onPressed: () {
//                     Get.to(() => const CartPage());
//                   },
//                   icon: const Icon(Icons.shopping_cart_outlined, size: 27),
//                 ),

//                 if (cartController.totalItems > 0)
//                   Positioned(
//                     right: 3,
//                     top: 3,
//                     child: Container(
//                       padding: const EdgeInsets.all(4),
//                       decoration: const BoxDecoration(
//                         color: Colors.red,
//                         shape: BoxShape.circle,
//                       ),
//                       child: Text(
//                         '${cartController.totalItems}',
//                         style: const TextStyle(
//                           fontSize: 10,
//                           color: Colors.white,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//               ],
//             );
//           }),

//           const SizedBox(width: 8),
//         ],
//       ),

//       body: Column(
//         children: [
//           // SEARCH BAR
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: TextField(
//               controller: searchController,
//               onChanged: controller.searchProducts,
//               decoration: InputDecoration(
//                 hintText: 'Search products...',
//                 prefixIcon: const Icon(Icons.search),
//                 suffixIcon: IconButton(
//                   onPressed: () {
//                     searchController.clear();
//                     controller.searchProducts('');
//                   },
//                   icon: const Icon(Icons.close),
//                 ),
//                 filled: true,
//                 fillColor: Colors.white,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(14),
//                   borderSide: BorderSide.none,
//                 ),
//               ),
//             ),
//           ),

//           // PRODUCTS
//           Expanded(
//             child: Obx(() {
//               if (controller.isLoading.value && controller.products.isEmpty) {
//                 return const Center(child: CircularProgressIndicator());
//               }

//               if (controller.errorMessage.value.isNotEmpty &&
//                   controller.products.isEmpty) {
//                 return Center(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       const Icon(
//                         Icons.error_outline,
//                         size: 50,
//                         color: Colors.red,
//                       ),
//                       const SizedBox(height: 12),
//                       Text(controller.errorMessage.value),
//                       const SizedBox(height: 12),
//                       ElevatedButton(
//                         onPressed: controller.fetchProducts,
//                         child: const Text('Retry'),
//                       ),
//                     ],
//                   ),
//                 );
//               }

//               final productList = controller.filteredProducts;

//               if (productList.isEmpty) {
//                 return const Center(child: Text('No products found'));
//               }

//               return RefreshIndicator(
//                 onRefresh: controller.refreshProducts,
//                 child: CustomScrollView(
//                   controller: scrollController,
//                   physics: const AlwaysScrollableScrollPhysics(),
//                   slivers: [
//                     SliverPadding(
//                       padding: const EdgeInsets.symmetric(horizontal: 12),
//                       sliver: SliverGrid(
//                         delegate: SliverChildBuilderDelegate((context, index) {
//                           return ProductCard(product: productList[index]);
//                         }, childCount: productList.length),
//                         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                           crossAxisCount:
//                               MediaQuery.of(context).size.width > 900
//                               ? 4
//                               : MediaQuery.of(context).size.width > 600
//                               ? 3
//                               : 2,
//                           crossAxisSpacing: 12,
//                           mainAxisSpacing: 12,
//                           childAspectRatio: 0.58,
//                         ),
//                       ),
//                     ),

//                     SliverToBoxAdapter(
//                       child: Obx(() {
//                         if (controller.isLoadingMore.value) {
//                           return const Padding(
//                             padding: EdgeInsets.all(20),
//                             child: Center(child: CircularProgressIndicator()),
//                           );
//                         }

//                         return const SizedBox(height: 20);
//                       }),
//                     ),
//                   ],
//                 ),
//               );
//             }),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ==========================================
// // PRODUCT CARD
// // ==========================================

// class ProductCard extends StatelessWidget {
//   final ProductModel product;

//   const ProductCard({super.key, required this.product});

//   String get placeholderUrl =>
//       'https://dummyjson.com/image/300x300/172554/ffffff?text=Product+${product.id}';

//   @override
//   Widget build(BuildContext context) {
//     final cartController = Get.find<CartController>();

//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withValues(alpha: 0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),

//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // PRODUCT IMAGE
//           Expanded(
//             flex: 6,
//             child: ClipRRect(
//               borderRadius: const BorderRadius.vertical(
//                 top: Radius.circular(16),
//               ),
//               child: Container(
//                 width: double.infinity,
//                 color: const Color(0xFFF1F3F8),
//                 child: Image.network(
//                   product.thumbnail.isNotEmpty
//                       ? product.thumbnail
//                       : placeholderUrl,
//                   fit: BoxFit.contain,
//                   loadingBuilder: (context, child, progress) {
//                     if (progress == null) return child;

//                     return const Center(
//                       child: CircularProgressIndicator(strokeWidth: 2),
//                     );
//                   },
//                   errorBuilder: (context, error, stackTrace) {
//                     return Image.network(
//                       placeholderUrl,
//                       fit: BoxFit.contain,
//                       errorBuilder: (context, error, stackTrace) {
//                         return const Center(
//                           child: Icon(
//                             Icons.image_not_supported_outlined,
//                             size: 45,
//                             color: Colors.grey,
//                           ),
//                         );
//                       },
//                     );
//                   },
//                 ),
//               ),
//             ),
//           ),

//           // PRODUCT DETAILS
//           Expanded(
//             flex: 5,
//             child: Padding(
//               padding: const EdgeInsets.all(10),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     product.category.toUpperCase(),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: const TextStyle(
//                       color: Colors.grey,
//                       fontSize: 10,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),

//                   const SizedBox(height: 5),

//                   Text(
//                     product.title,
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                     style: const TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.bold,
//                       color: Color(0xFF172554),
//                     ),
//                   ),

//                   const Spacer(),

//                   // PRICE AND RATING
//                   Row(
//                     children: [
//                       const Icon(Icons.star, color: Colors.amber, size: 16),
//                       const SizedBox(width: 4),
//                       Text(
//                         product.rating.toStringAsFixed(1),
//                         style: const TextStyle(fontSize: 12),
//                       ),
//                       const Spacer(),
//                       Flexible(
//                         child: Text(
//                           '\$${product.price.toStringAsFixed(2)}',
//                           overflow: TextOverflow.ellipsis,
//                           style: const TextStyle(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 14,
//                             color: Color(0xFF172554),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),

//                   const SizedBox(height: 8),

//                   // ADD TO CART BUTTON
//                   SizedBox(
//                     width: double.infinity,
//                     height: 36,
//                     child: ElevatedButton.icon(
//                       onPressed: () {
//                         cartController.addToCart(product);
//                       },
//                       icon: const Icon(Icons.add_shopping_cart, size: 15),
//                       label: const Text(
//                         'Add to Cart',
//                         style: TextStyle(fontSize: 12),
//                       ),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF172554),
//                         foregroundColor: Colors.white,
//                         elevation: 0,
//                         padding: const EdgeInsets.symmetric(horizontal: 4),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ==========================================
// // CART PAGE
// // ==========================================

// class CartPage extends StatelessWidget {
//   const CartPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final cartController = Get.find<CartController>();

//     return Scaffold(
//       backgroundColor: const Color(0xFFF6F7FB),

//       appBar: AppBar(
//         backgroundColor: const Color(0xFF172554),
//         foregroundColor: Colors.white,
//         title: const Text(
//           'My Cart',
//           style: TextStyle(fontWeight: FontWeight.bold),
//         ),
//         actions: [
//           IconButton(
//             onPressed: () {
//               cartController.clearCart();
//             },
//             icon: const Icon(Icons.delete_outline),
//             tooltip: 'Clear cart',
//           ),
//         ],
//       ),

//       body: Obx(() {
//         if (cartController.cartItems.isEmpty) {
//           return Center(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 const Icon(
//                   Icons.shopping_cart_outlined,
//                   size: 80,
//                   color: Colors.grey,
//                 ),
//                 const SizedBox(height: 16),
//                 const Text(
//                   'Your cart is empty!',
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 12),
//                 ElevatedButton(
//                   onPressed: () => Get.back(),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF172554),
//                     foregroundColor: Colors.white,
//                   ),
//                   child: const Text('Continue Shopping'),
//                 ),
//               ],
//             ),
//           );
//         }

//         return Column(
//           children: [
//             Expanded(
//               child: ListView.builder(
//                 padding: const EdgeInsets.all(12),
//                 itemCount: cartController.cartItems.length,
//                 itemBuilder: (context, index) {
//                   final item = cartController.cartItems[index];
//                   final product = item.product;

//                   return Card(
//                     color: Colors.white,
//                     elevation: 1,
//                     margin: const EdgeInsets.only(bottom: 12),
//                     child: Padding(
//                       padding: const EdgeInsets.all(10),
//                       child: Row(
//                         children: [
//                           // PRODUCT IMAGE
//                           ClipRRect(
//                             borderRadius: BorderRadius.circular(10),
//                             child: Image.network(
//                               product.thumbnail,
//                               width: 85,
//                               height: 85,
//                               fit: BoxFit.contain,
//                               errorBuilder: (context, error, stackTrace) {
//                                 return const SizedBox(
//                                   width: 85,
//                                   height: 85,
//                                   child: Icon(Icons.image_not_supported),
//                                 );
//                               },
//                             ),
//                           ),

//                           const SizedBox(width: 12),

//                           // PRODUCT INFORMATION
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   product.title,
//                                   maxLines: 2,
//                                   overflow: TextOverflow.ellipsis,
//                                   style: const TextStyle(
//                                     fontWeight: FontWeight.bold,
//                                     fontSize: 14,
//                                   ),
//                                 ),

//                                 const SizedBox(height: 6),

//                                 Text(
//                                   '\$${product.price.toStringAsFixed(2)}',
//                                   style: const TextStyle(
//                                     color: Color(0xFF172554),
//                                     fontWeight: FontWeight.bold,
//                                     fontSize: 15,
//                                   ),
//                                 ),

//                                 const SizedBox(height: 8),

//                                 // QUANTITY CONTROLS
//                                 Row(
//                                   children: [
//                                     IconButton(
//                                       onPressed: () {
//                                         cartController.decreaseQuantity(item);
//                                       },
//                                       icon: const Icon(
//                                         Icons.remove_circle_outline,
//                                       ),
//                                       padding: EdgeInsets.zero,
//                                       constraints: const BoxConstraints(
//                                         minWidth: 32,
//                                         minHeight: 32,
//                                       ),
//                                     ),

//                                     Text(
//                                       '${item.quantity}',
//                                       style: const TextStyle(
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),

//                                     IconButton(
//                                       onPressed: () {
//                                         cartController.increaseQuantity(item);
//                                       },
//                                       icon: const Icon(
//                                         Icons.add_circle_outline,
//                                       ),
//                                       padding: EdgeInsets.zero,
//                                       constraints: const BoxConstraints(
//                                         minWidth: 32,
//                                         minHeight: 32,
//                                       ),
//                                     ),

//                                     const Spacer(),

//                                     IconButton(
//                                       onPressed: () {
//                                         cartController.removeItem(item);
//                                       },
//                                       icon: const Icon(
//                                         Icons.delete_outline,
//                                         color: Colors.red,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),

//             // CART TOTAL AND CHECKOUT
//             Container(
//               padding: const EdgeInsets.all(20),
//               color: Colors.white,
//               child: SafeArea(
//                 top: false,
//                 child: Column(
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         const Text(
//                           'Total Items',
//                           style: TextStyle(fontSize: 15),
//                         ),
//                         Text(
//                           '${cartController.totalItems}',
//                           style: const TextStyle(fontWeight: FontWeight.bold),
//                         ),
//                       ],
//                     ),

//                     const SizedBox(height: 10),

//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         const Text('Subtotal', style: TextStyle(fontSize: 17)),
//                         Text(
//                           '\$${cartController.subtotal.toStringAsFixed(2)}',
//                           style: const TextStyle(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 20,
//                             color: Color(0xFF172554),
//                           ),
//                         ),
//                       ],
//                     ),

//                     const SizedBox(height: 18),

//                     SizedBox(
//                       width: double.infinity,
//                       height: 50,
//                       child: ElevatedButton(
//                         onPressed: cartController.isCheckingOut.value
//                             ? null
//                             : cartController.checkout,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: const Color(0xFF172554),
//                           foregroundColor: Colors.white,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                         child: cartController.isCheckingOut.value
//                             ? const CircularProgressIndicator(
//                                 color: Colors.white,
//                               )
//                             : const Text(
//                                 'Checkout',
//                                 style: TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 16,
//                                 ),
//                               ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         );
//       }),
//     );
//   }
// }
