import 'package:flutter/material.dart';
import '../models/product.model.dart';
import '../models/user.model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class ProductDetailModal extends StatefulWidget {
  final ProductModel product;
  final UserModel? currentUser;

  const ProductDetailModal({
    super.key,
    required this.product,
    this.currentUser,
  });

  @override
  State<ProductDetailModal> createState() => _ProductDetailModalState();
}

class _ProductDetailModalState extends State<ProductDetailModal> {
  int _quantity = 1;
  bool _isAdding = false;

  String _imageUrl(String? imageFilename) {
    if (imageFilename == null || imageFilename.isEmpty) return '';
    if (imageFilename.startsWith('http')) return imageFilename;
    return '${AppConstants.uploadsUrl}/$imageFilename';
  }

  Future<void> _addToCart() async {
    if (widget.currentUser == null) return;
    setState(() => _isAdding = true);

    try {
      final success = await ApiService.addToCart(
        widget.currentUser!.id,
        widget.product.id,
        _quantity,
      );

      if (mounted) {
        setState(() => _isAdding = false);
        if (success) {
          Navigator.pop(context);
          _showSnackBar('Added $_quantity × "${widget.product.name}" to cart.');
        } else {
          _showSnackBar('Failed to add item to cart. Please try again.', isErr: true);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isAdding = false);
        _showSnackBar('An error occurred: $e', isErr: true);
      }
    }
  }

  void _showSnackBar(String msg, {bool isErr = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isErr ? Colors.redAccent : AppConstants.accentColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = _imageUrl(widget.product.imageUrl);
    final isCustomer = widget.currentUser?.role == 'customer';

    return Container(
      decoration: const BoxDecoration(
        color: AppConstants.cardColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag indicator handle
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Scrollable details content
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // High-res Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            height: 240,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _imagePlaceholder(),
                          )
                        : _imagePlaceholder(),
                  ),
                  const SizedBox(height: 20),
                  // Category tag
                  if (widget.product.categoryName != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppConstants.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        widget.product.categoryName!,
                        style: const TextStyle(
                          color: AppConstants.primaryColor,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  // Product Name
                  Text(
                    widget.product.name,
                    style: const TextStyle(
                      color: AppConstants.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Price tag
                  Row(
                    children: [
                      const Text(
                        'Price: ',
                        style: TextStyle(
                          color: AppConstants.textSecondary,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '₱${widget.product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppConstants.secondaryColor,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Description Label
                  const Text(
                    'About this item',
                    style: TextStyle(
                      color: AppConstants.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Description text
                  Text(
                    widget.product.description != null && widget.product.description!.isNotEmpty
                        ? widget.product.description!
                        : 'No description provided for this product.',
                    style: const TextStyle(
                      color: AppConstants.textSecondary,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Interactive Customer Quantity Selection
                  if (isCustomer) ...[
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Select Quantity',
                          style: TextStyle(
                            color: AppConstants.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove, size: 18, color: AppConstants.textSecondary),
                                onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                              ),
                              Text(
                                '$_quantity',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: AppConstants.textPrimary,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add, size: 18, color: AppConstants.textSecondary),
                                onPressed: () => setState(() => _quantity++),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          
          // Bottom Actions
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF1F5F9),
                      foregroundColor: AppConstants.textPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Close Details',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                if (isCustomer) ...[
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _isAdding ? null : _addToCart,
                      icon: const Icon(Icons.add_shopping_cart_rounded, color: Colors.white, size: 20),
                      label: const Text(
                        'Add to Cart',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 240,
      width: double.infinity,
      color: const Color(0xFFF1F5F9),
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: AppConstants.textLight,
          size: 64,
        ),
      ),
    );
  }
}
