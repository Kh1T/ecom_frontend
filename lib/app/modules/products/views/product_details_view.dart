import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/products_controller.dart';
import '../../home/controllers/home_controller.dart';

class ProductDetailsView extends StatefulWidget {
  final Product product;

  const ProductDetailsView({super.key, required this.product});

  @override
  State<ProductDetailsView> createState() => _ProductDetailsViewState();
}

class _ProductDetailsViewState extends State<ProductDetailsView> {
  int selectedColor = 0;
  int selectedStorage = 1;

  static const background = Color(0xFFFFFFFF);
  static const muted = Color(0xFF697180);
  static const softSurface = Color(0xFFF3F5F7);
  static const ink = Color(0xFF111318);

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final price = '\$${product.price.toStringAsFixed(2)}';
    final category = product.category.trim().isEmpty
        ? 'PRODUCT'
        : product.category.toUpperCase();

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: ink, size: 24),
          onPressed: Get.back,
        ),
        title: const Text(
          'Product Details',
          style: TextStyle(
            color: ink,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(24, 6, 24, 12),
        child: SizedBox(
          height: 58,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              textStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: () {
              Get.back();
              if (Get.isRegistered<HomeController>()) {
                Get.find<HomeController>().addToCart(product);
              }
            },
            child: const Text('Add to Cart'),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 230,
                width: double.infinity,
                child: _buildProductImage(product.firstImageUrl, product.name),
              ),
              const SizedBox(height: 4),
              Text(
                'NOVA / $category',
                style: const TextStyle(
                  color: muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: .5,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                product.name,
                style: const TextStyle(
                  color: ink,
                  fontSize: 24,
                  height: 1.05,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    price,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'In stock · ${product.stockQuantity}',
                    style: const TextStyle(color: muted, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildFeatureRow(),
              const SizedBox(height: 14),
              _buildColorSection(),
              const SizedBox(height: 14),
              _buildStorageSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductImage(String? url, String name) {
    if (url == null || url.isEmpty) {
      return const Center(
        child: Icon(Icons.phone_android, size: 150, color: Colors.black26),
      );
    }
    final image = (url.startsWith('http://') || url.startsWith('https://'))
        ? Image.network(url, fit: BoxFit.contain)
        : Image.asset(url, fit: BoxFit.contain);
    return Center(child: image);
  }

  Widget _buildFeatureRow() {
    const labels = ['50MP camera', 'OLED display', 'Fast charge'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: softSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: labels
            .map(
              (label) => Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF454D5B),
                    fontSize: 12,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildColorSection() {
    const colors = [Color(0xFF272B31), Color(0xFFEAE7DF), Color(0xFF536B84)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Color',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            Text('Space Black', style: TextStyle(color: muted, fontSize: 14)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: List.generate(colors.length, (index) {
            final selected = selectedColor == index;
            return GestureDetector(
              onTap: () => setState(() => selectedColor = index),
              child: Container(
                width: 58,
                height: 58,
                margin: const EdgeInsets.only(right: 20),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? ink : const Color(0xFFDCE1E7),
                    width: selected ? 2.5 : 2,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors[index],
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildStorageSection() {
    const labels = ['128GB', '256GB', '512GB'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Storage',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        Row(
          children: List.generate(labels.length, (index) {
            final selected = selectedStorage == index;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => selectedStorage = index),
                child: Container(
                  height: 58,
                  margin: EdgeInsets.only(
                    right: index == labels.length - 1 ? 0 : 14,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? ink : softSurface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    labels[index],
                    style: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF454D5B),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
