import 'package:flutter/material.dart';
import '../models/product.model.dart';
import '../utils/constants.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final bool isAdmin;
  final VoidCallback? onAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
    required this.onTap,
    required this.isFavorite,
    required this.onToggleFavorite,
    this.isAdmin = true,
    this.onAddToCart,
  });

  String _imageUrl(String? imageFilename) {
    if (imageFilename == null || imageFilename.isEmpty) return '';
    if (imageFilename.startsWith('http')) return imageFilename;
    return '${AppConstants.uploadsUrl}/$imageFilename';
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = _imageUrl(product.imageUrl);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppConstants.cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppConstants.softShadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Product Image with category and favorite overlay
              Stack(
                children: [
                  Hero(
                    tag: 'product-img-${product.id}',
                    child: imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _imagePlaceholder(),
                          )
                        : _imagePlaceholder(),
                  ),
                  // Category tag
                  if (product.categoryName != null)
                    Positioned(
                      top: 16,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          product.categoryName!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  // Favorite Action
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onToggleFavorite,
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite
                                ? Colors.red
                                : AppConstants.textSecondary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // Product details & actions
              Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            style: const TextStyle(
                              color: AppConstants.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              letterSpacing: -0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          // Price with elegant design
                          ShaderMask(
                            shaderCallback: (bounds) => AppConstants
                                .cardPriceGradient
                                .createShader(bounds),
                            child: Text(
                              '₱${product.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Colors.white, // fallback
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          // Brief description preview
                          if (product.description != null &&
                              product.description!.isNotEmpty)
                            Text(
                              product.description!,
                              style: const TextStyle(
                                color: AppConstants.textSecondary,
                                fontSize: 13,
                                height: 1.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Actions (edit & delete for Admin, add to cart for Customer)
                    if (isAdmin)
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined,
                                color: AppConstants.primaryColor),
                            tooltip: 'Edit Product',
                            onPressed: onEdit,
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.redAccent),
                            tooltip: 'Delete Product',
                            onPressed: onDelete,
                          ),
                        ],
                      )
                    else if (onAddToCart != null)
                      IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor:
                              AppConstants.primaryColor.withOpacity(0.1),
                          foregroundColor: AppConstants.primaryColor,
                          padding: const EdgeInsets.all(12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        icon: const Icon(Icons.add_shopping_cart_rounded),
                        tooltip: 'Add to Cart',
                        onPressed: onAddToCart,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 180,
      width: double.infinity,
      color: const Color(0xFFF1F5F9),
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: AppConstants.textLight,
          size: 48,
        ),
      ),
    );
  }
}
