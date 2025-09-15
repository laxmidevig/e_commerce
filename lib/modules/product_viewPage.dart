import 'package:e_commerce/common_textStyles/api_service.dart';
import 'package:e_commerce/common_textStyles/common_colors.dart';
import 'package:e_commerce/common_textStyles/common_textStyles.dart';
import 'package:e_commerce/controller/product_contoller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/product_model.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  List<Map<String, dynamic>> _reviews = [];
  bool _isLoading = true;

  final TextEditingController _reviewController = TextEditingController();
  final ProductController controller = Get.put(ProductController());

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    try {
      final data = await ApiService.fetchReviews(widget.product.id);
      setState(() {
        _reviews = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      debugPrint("Error loading reviews: $e");
    }
  }

  void _addReview() {
    final text = _reviewController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _reviews.insert(0, {
        "postId": widget.product.id,
        "id": DateTime.now().millisecondsSinceEpoch,
        "name": "You",
        "email": "you@example.com",
        "body": text,
      });
      _reviewController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Review added")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: AppTextStyles.backgroundColor,
      appBar: AppBar(title: Text("Product ${product.id}",style: AppTextStyles.appHeading(context,color: AppColors.primary),
      ),        leading: const BackButton(color: Colors.black),
        backgroundColor: Colors.transparent,        elevation: 0,

        centerTitle: true,
      actions: [
        Obx(() {
          final isFav = controller.isFavourite(product);
          return IconButton(
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? Colors.red : Colors.white),
            onPressed: () => controller.toggleFavourite(product),
          );
        })
      ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(product.title,
                style:AppTextStyles.valueText(context)),

      const SizedBox(height: 8),
            Text(product.body),
            const Divider(height: 32),


             Text("Reviews",
style:AppTextStyles.valueText(context)),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _reviews.isEmpty
                ?  Text("No reviews yet.",style: AppTextStyles.valueText(context),)
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _reviews.length,
              itemBuilder: (context, index) {
                final review = _reviews[index];
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review["name"],
                        style: AppTextStyles.labelText(context)
                      ),
                      const SizedBox(height: 4,),
                      Text(
                        review["email"] ?? "",
                          style: AppTextStyles.valueText(context)
                      ),
                      const SizedBox(height: 6),
                      Text(
                        review["body"],
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _reviewController,
              decoration: InputDecoration(
                labelText: "Add a review",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _addReview,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}
