import 'package:e_commerce/common_textStyles/common_colors.dart';
import 'package:e_commerce/common_textStyles/common_textStyles.dart';
import 'package:e_commerce/controller/product_contoller.dart';
import 'package:e_commerce/modules/favorite_list.dart';
import 'package:e_commerce/modules/product_viewPage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductListPage extends StatefulWidget {


  @override
  State<ProductListPage> createState() => _ProductListPageState();
}
class _ProductListPageState extends State<ProductListPage> {
  final ProductController controller = Get.put(ProductController());
  final TextEditingController _pageController = TextEditingController();
  final TextEditingController _limitController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller.loadProducts(page: 0, limit: 10);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppTextStyles.backgroundColor,
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: const BackButton(color: Colors.black),
        automaticallyImplyLeading: true,
        title: Text(
          "E-Commerce Products",
          style: AppTextStyles.appHeading(context, color: AppColors.primary),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.favorite,
              color: AppColors.red,
            ),
            onPressed: () {
              Get.to(() => FavouritesScreen());
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: SizedBox(
                    height:50,
                    child: TextField(
                      controller: _pageController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: "Page",
                        hintStyle: AppTextStyles.valueText(context),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height:50,
                    child: TextField(
                      controller: _limitController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: "Limit",
                        hintStyle: AppTextStyles.valueText(context),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    int page = int.tryParse(_pageController.text) ?? 0;
                    int limit = int.tryParse(_limitController.text) ?? 10;
                    controller.loadProducts(page: page, limit: limit);
                    controller.products.clear();
                    controller.update();
                  },
                  child:  Text("Load",style: AppTextStyles.labelText(context,color: AppColors.white),),
                ),
              ],
            ),

            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search products...",
                  hintStyle: AppTextStyles.valueText(context),
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (value) => controller.filterProducts(value),
              ),
            ),

            // Products list
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.products.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.products.isEmpty) {
                  return const Center(child: Text("No products found."));
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    await controller.refreshProducts();
                  },
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (scrollInfo) {
                      if (!controller.isLoading.value &&
                          scrollInfo.metrics.pixels ==
                              scrollInfo.metrics.maxScrollExtent) {
                        controller.loadProducts();
                      }
                      return true;
                    },
                    child: ListView.builder(
                      itemCount: controller.products.length,
                      itemBuilder: (context, index) {
                        final product = controller.products[index];
                        final seller = controller.getSellerName(product.userId);

                        return Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 5),
                          child: ListTile(
                            leading: Image.network(
                              "https://picsum.photos/id/${product.id}/100/100",
                              fit: BoxFit.cover,
                            ),
                            title: Text(
                              product.title,
                              style: AppTextStyles.labelText(context),
                            ),
                            subtitle: Text(
                              "${product.body}\n Seller: $seller",
                              style: AppTextStyles.valueText(
                                  context, color: AppColors.primary),
                            ),
                            isThreeLine: true,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ProductDetailsScreen(product: product),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
