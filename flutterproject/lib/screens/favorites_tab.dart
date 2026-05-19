import 'package:flutter/material.dart';
import '../models/product.model.dart';
import '../utils/constants.dart';
import '../widgets/product_card.dart';
import '../widgets/product_detail_modal.dart';

class FavoritesTab extends StatefulWidget {
  final List<ProductModel> favoriteProducts;
  final Function(ProductModel) onToggleFavorite;
  final Function(ProductModel) onEdit;
  final Function(ProductModel) onDelete;
  final bool isAdmin;

  const FavoritesTab({
    super.key,
    required this.favoriteProducts,
    required this.onToggleFavorite,
    required this.onEdit,
    required this.onDelete,
    this.isAdmin = true,
  });

  @override
  State<FavoritesTab> createState() => _FavoritesTabState();
}

class _FavoritesTabState extends State<FavoritesTab> {
  void _showProductDetails(ProductModel product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) =>
            ProductDetailModal(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.favoriteProducts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AppConstants.secondaryColor.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_border,
                  size: 80,
                  color: AppConstants.secondaryColor,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Your Favorites is Empty',
                style: TextStyle(
                  color: AppConstants.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Bookmark products in the catalog to quickly find and access them here.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppConstants.textSecondary,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
      itemCount: widget.favoriteProducts.length,
      itemBuilder: (context, index) {
        final product = widget.favoriteProducts[index];
        return ProductCard(
          product: product,
          isFavorite: true,
          onToggleFavorite: () => widget.onToggleFavorite(product),
          onEdit: () => widget.onEdit(product),
          onDelete: () => widget.onDelete(product),
          onTap: () => _showProductDetails(product),
          isAdmin: widget.isAdmin,
          onAddToCart: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('"${product.name}" added to cart! 🛒'),
                backgroundColor: AppConstants.accentColor,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                duration: const Duration(seconds: 2),
              ),
            );
          },
        );
      },
    );
  }
}
