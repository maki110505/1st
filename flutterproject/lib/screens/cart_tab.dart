import 'package:flutter/material.dart';
import '../models/cart_item.model.dart';
import '../models/user.model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class CartTab extends StatefulWidget {
  final UserModel currentUser;
  final VoidCallback onCartChanged;

  const CartTab({
    super.key,
    required this.currentUser,
    required this.onCartChanged,
  });

  @override
  State<CartTab> createState() => _CartTabState();
}

class _CartTabState extends State<CartTab> {
  List<CartItemModel> _cartItems = [];
  bool _isLoading = true;
  bool _isCheckingOut = false;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final items = await ApiService.getCart(widget.currentUser.id);
      if (mounted) {
        setState(() {
          _cartItems = items;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  double get _subtotal {
    return _cartItems.fold(0.0, (sum, item) => sum + item.total);
  }

  double get _shipping => _cartItems.isEmpty ? 0.0 : 49.00; // Flat rate shipping

  double get _grandTotal => _subtotal + _shipping;

  Future<void> _updateQuantity(CartItemModel item, int newQty) async {
    final originalQty = item.quantity;
    setState(() {
      if (newQty <= 0) {
        _cartItems.removeWhere((i) => i.productId == item.productId);
      } else {
        item.quantity = newQty;
      }
    });

    final success = await ApiService.updateCartQuantity(
      widget.currentUser.id,
      item.productId,
      newQty,
    );

    if (success) {
      widget.onCartChanged();
    } else {
      // Revert if API failed
      setState(() {
        if (newQty <= 0) {
          item.quantity = originalQty;
          _cartItems.add(item);
        } else {
          item.quantity = originalQty;
        }
      });
      _showSnackBar('Failed to update quantity. Please try again.', isError: true);
    }
  }

  Future<void> _removeItem(CartItemModel item) async {
    final originalItems = List<CartItemModel>.from(_cartItems);
    setState(() {
      _cartItems.removeWhere((i) => i.productId == item.productId);
    });

    final success = await ApiService.removeFromCart(
      widget.currentUser.id,
      item.productId,
    );

    if (success) {
      widget.onCartChanged();
      _showSnackBar('"${item.name}" removed from cart.');
    } else {
      setState(() {
        _cartItems = originalItems;
      });
      _showSnackBar('Failed to remove item. Please try again.', isError: true);
    }
  }

  Future<void> _placeOrder() async {
    if (_cartItems.isEmpty) return;

    setState(() => _isCheckingOut = true);

    try {
      final success = await ApiService.placeOrder(
        widget.currentUser.id,
        _grandTotal,
      );

      if (success && mounted) {
        widget.onCartChanged();
        _showOrderSuccessDialog();
        setState(() {
          _cartItems = [];
          _isCheckingOut = false;
        });
      } else {
        setState(() => _isCheckingOut = false);
        _showSnackBar('Checkout failed. Please try again.', isError: true);
      }
    } catch (e) {
      setState(() => _isCheckingOut = false);
      _showSnackBar('Checkout failed: $e', isError: true);
    }
  }

  void _showOrderSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: const Center(
          child: Icon(
            Icons.check_circle_rounded,
            color: Colors.green,
            size: 68,
          ),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Order Placed!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppConstants.textPrimary,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Your order has been recorded successfully! You can track the status under the Orders tab.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppConstants.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          Center(
            child: SizedBox(
              width: 140,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  'Great!',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : AppConstants.accentColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _imageUrl(String? imageFilename) {
    if (imageFilename == null || imageFilename.isEmpty) return '';
    if (imageFilename.startsWith('http')) return imageFilename;
    return '${AppConstants.uploadsUrl}/$imageFilename';
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadCart,
            child: _cartItems.isEmpty
                ? _buildEmptyCartView()
                : Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                          itemCount: _cartItems.length,
                          itemBuilder: (context, index) {
                            final item = _cartItems[index];
                            final imgUrl = _imageUrl(item.imageUrl);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(22),
                                boxShadow: AppConstants.softShadow,
                              ),
                              child: Row(
                                children: [
                                  // Product image
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: imgUrl.isNotEmpty
                                        ? Image.network(
                                            imgUrl,
                                            width: 72,
                                            height: 72,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => _recentPlaceholder(),
                                          )
                                        : _recentPlaceholder(),
                                  ),
                                  const SizedBox(width: 16),
                                  // Title and Price
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          style: const TextStyle(
                                            color: AppConstants.textPrimary,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (item.categoryName != null)
                                          Padding(
                                            padding: const EdgeInsets.only(top: 2),
                                            child: Text(
                                              item.categoryName!,
                                              style: const TextStyle(
                                                color: AppConstants.textLight,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '₱${item.price.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            color: AppConstants.primaryColor,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Quantity +/- actions
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      IconButton(
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                        onPressed: () => _removeItem(item),
                                      ),
                                      const SizedBox(height: 8),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF1F5F9),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Row(
                                          children: [
                                            GestureDetector(
                                              onTap: () => _updateQuantity(item, item.quantity - 1),
                                              child: const Padding(
                                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                child: Icon(Icons.remove, size: 16, color: AppConstants.textSecondary),
                                              ),
                                            ),
                                            Text(
                                              '${item.quantity}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                                color: AppConstants.textPrimary,
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () => _updateQuantity(item, item.quantity + 1),
                                              child: const Padding(
                                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                child: Icon(Icons.add, size: 16, color: AppConstants.textSecondary),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      // Checkout Summary section at the bottom
                      _buildSummarySection(),
                    ],
                  ),
          );
  }

  Widget _buildSummarySection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subtotal',
                style: TextStyle(color: AppConstants.textSecondary, fontWeight: FontWeight.w500),
              ),
              Text(
                '₱${_subtotal.toStringAsFixed(2)}',
                style: const TextStyle(color: AppConstants.textPrimary, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Shipping Fee',
                style: TextStyle(color: AppConstants.textSecondary, fontWeight: FontWeight.w500),
              ),
              Text(
                '₱${_shipping.toStringAsFixed(2)}',
                style: const TextStyle(color: AppConstants.textPrimary, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Price',
                style: TextStyle(color: AppConstants.textPrimary, fontWeight: FontWeight.w800, fontSize: 16),
              ),
              ShaderMask(
                shaderCallback: (bounds) => AppConstants.cardPriceGradient.createShader(bounds),
                child: Text(
                  '₱${_grandTotal.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 0,
            ),
            onPressed: _isCheckingOut ? null : _placeOrder,
            child: _isCheckingOut
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                  )
                : const Text(
                    'Place Order Now',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCartView() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(32),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppConstants.primaryColor.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_cart_outlined,
                size: 64,
                color: AppConstants.primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Your Cart is Empty',
              style: TextStyle(
                color: AppConstants.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add items from the Product Catalog to get started on your shopping journey!',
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

  Widget _recentPlaceholder() {
    return Container(
      width: 72,
      height: 72,
      color: const Color(0xFFF1F5F9),
      child: const Icon(
        Icons.image_outlined,
        color: AppConstants.textLight,
        size: 24,
      ),
    );
  }
}
