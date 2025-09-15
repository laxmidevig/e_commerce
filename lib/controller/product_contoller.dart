import 'package:e_commerce/common_textStyles/api_service.dart';
import 'package:e_commerce/model/seller_model.dart';
import 'package:get/get.dart';
import '../model/product_model.dart';

class ProductController extends GetxController {
  var products = <Product>[].obs;
  var sellers = <Seller>[].obs;
  var isLoading = false.obs;
  var page = 0.obs;
  final int limit = 10;
  var favourites = <Product>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadSellers();
    loadProducts(page: 0, limit: 10);
  }

  Future<void> loadSellers() async {
    try {
      sellers.value = await ApiService.fetchSellers();
    } catch (e) {
      print("Error loading sellers: $e");
    }
  }

  Future<void> loadProducts({int page = 0, int limit = 10}) async {
    if (isLoading.value) return;
    isLoading.value = true;

    try {
      final start = page * limit;
      final newProducts = await ApiService.fetchProducts(start: start, limit: limit);

      if (newProducts.isNotEmpty) {
        if (page == 0) {
          products.clear();
        }
        products.addAll(newProducts);
        print("Products count: ${products.length}");
      }
    } catch (e) {
      print("Error loading products: $e");
    } finally {
      isLoading.value = false;
    }
  }


  Future<void> refreshProducts() async {
    try {
      isLoading.value = true;
      page.value = 0;
      products.clear();

      final newProducts = await ApiService.fetchProducts(
        start: 0,
        limit: limit,
      );

      products.assignAll(newProducts);
      page.value = 1;
    } catch (e) {
      print("Error refreshing products: $e");
    } finally {
      isLoading.value = false;
    }
  }

  String getSellerName(int userId) {
    final seller = sellers.firstWhereOrNull((s) => s.id == userId);
    return seller?.name ?? "Unknown";
  }

  void filterProducts(String keyword) {
    if (keyword.isEmpty) {
      refreshProducts();
    } else {
      final allProducts = products.toList();
      products.value = allProducts.where((p) =>
      p.title.toLowerCase().contains(keyword.toLowerCase()) ||
          p.body.toLowerCase().contains(keyword.toLowerCase())
      ).toList();
    }
  }
  Future<void> loadFavourites() async {
    favourites.value = await ApiService.loadFavourites();
  }

  void toggleFavourite(Product product) {
    if (isFavourite(product)) {
      favourites.removeWhere((p) => p.id == product.id);
    } else {
      favourites.add(product);
    }
    ApiService.saveFavourites(favourites);
  }

  bool isFavourite(Product product) {
    return favourites.any((p) => p.id == product.id);
  }

}
