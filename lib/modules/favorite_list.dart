import 'package:e_commerce/controller/product_contoller.dart';
import 'package:e_commerce/modules/product_viewPage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductController>();

    return Scaffold(
      appBar: AppBar(title: const Text("Favourites")),
      body: Obx(() {
        if (controller.favourites.isEmpty) {
          return const Center(child: Text("No favourites yet."));
        }
        return ListView.builder(
          itemCount: controller.favourites.length,
          itemBuilder: (context, index) {
            final product = controller.favourites[index];
            return Padding(
              padding: const EdgeInsets.all(10.0),
              child: ListTile(
                title: Text(product.title),
                subtitle: Text(product.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => controller.toggleFavourite(product),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailsScreen(product: product),
                    ),
                  );
                },
              ),
            );
          },
        );
      }),
    );
  }
}
