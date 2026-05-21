import 'package:flutter/material.dart';
import '../models/product.model.dart';
import '../models/user.model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import '../widgets/product_detail_modal.dart';

class HomeTab extends StatefulWidget {
  final UserModel? currentUser;
  final int favoriteCount;
  final Function(int)? onNavigate;
  final VoidCallback? onCartUpdated;

  const HomeTab({
    super.key,
    required this.currentUser,
    required this.favoriteCount,
    this.onNavigate,
    this.onCartUpdated,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  List<ProductModel> _recentProducts = [];
  int _totalProducts = 0;
  int _totalCategories = 0;
  int _cartItemCount = 0;
  int _orderCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final products = await ApiService.getProducts();
      final categories = await ApiService.getCategories();

      if (widget.currentUser != null && widget.currentUser!.role == 'customer') {
        final cartItems = await ApiService.getCart(widget.currentUser!.id);
        final orders = await ApiService.getOrders(widget.currentUser!.id);
        if (mounted) {
          setState(() {
            _cartItemCount = cartItems.fold(0, (sum, item) => sum + item.quantity);
            _orderCount = orders.where((o) => o.status.toLowerCase() != 'delivered').length;
          });
        }
      }

      if (mounted) {
        setState(() {
          _totalProducts = products.length;
          _totalCategories = categories.length;
          _recentProducts = products.take(5).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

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
        builder: (context, scrollController) => ProductDetailModal(
          product: product,
          currentUser: widget.currentUser,
        ),
      ),
    ).then((_) {
      if (widget.onCartUpdated != null) {
        widget.onCartUpdated!();
      }
    });
  }

  void _instantAddToCart(ProductModel product) async {
    if (widget.currentUser == null) return;
    final success = await ApiService.addToCart(
      widget.currentUser!.id,
      product.id,
      1,
    );

    if (success) {
      _showSnackBar('"${product.name}" added to cart.');
      _loadDashboardData();
      if (widget.onCartUpdated != null) {
        widget.onCartUpdated!();
      }
    } else {
      _showSnackBar('Failed to add item to cart. Please try again.', isErr: true);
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
    final userName = widget.currentUser?.name ?? 'Mark Caples';
    final userEmail = widget.currentUser?.email ?? 'test@example.com';
    final isAdmin = widget.currentUser?.role == 'admin';

    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppConstants.headerGradient,
                borderRadius: BorderRadius.circular(28),
                boxShadow: AppConstants.premiumShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        child: Text(
                          userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isAdmin ? 'Administrator Portal 🛡' : 'Welcome back, 👋',
                              style: const TextStyle(
                                color: Color(0xFFE0E7FF),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              userName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      userEmail,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Statistics Grid Depending on Role
            Text(
              isAdmin ? 'Business Overview' : 'My Shopping Activity',
              style: const TextStyle(
                color: AppConstants.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 16),
            
            _buildStatsGrid(isAdmin),

            const SizedBox(height: 28),

            // Quick Actions (Only for Customer)
            if (!isAdmin) ...[
              const Text(
                'Quick Actions',
                style: TextStyle(
                  color: AppConstants.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 14),
              _buildQuickActionsRow(),
              const SizedBox(height: 28),
            ],

            // Shelf Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isAdmin ? 'Recent Additions' : 'Recommended for You',
                  style: const TextStyle(
                    color: AppConstants.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                if (_recentProducts.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_rounded, color: AppConstants.primaryColor),
                    onPressed: () {
                      if (widget.onNavigate != null) {
                        widget.onNavigate!(1); // Navigate to Products Catalog
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            
            _buildRecentShelf(isAdmin),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(bool isAdmin) {
    if (isAdmin) {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.45,
        children: [
          _buildStatCard(
            title: 'Total Products',
            value: '$_totalProducts',
            icon: Icons.inventory_2_outlined,
            color: AppConstants.primaryColor,
          ),
          _buildStatCard(
            title: 'Categories',
            value: '$_totalCategories',
            icon: Icons.category_outlined,
            color: AppConstants.accentColor,
          ),
          _buildStatCard(
            title: 'Admin Favorites',
            value: '${widget.favoriteCount}',
            icon: Icons.favorite_outline,
            color: AppConstants.secondaryColor,
          ),
          _buildStatCard(
            title: 'System Health',
            value: 'Online',
            icon: Icons.cloud_done_outlined,
            color: Colors.green,
          ),
        ],
      );
    } else {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.45,
        children: [
          _buildStatCard(
            title: 'Items in Cart',
            value: '$_cartItemCount',
            icon: Icons.shopping_cart_outlined,
            color: AppConstants.primaryColor,
          ),
          _buildStatCard(
            title: 'Active Orders',
            value: '$_orderCount',
            icon: Icons.local_shipping_outlined,
            color: AppConstants.accentColor,
          ),
          _buildStatCard(
            title: 'My Bookmarks',
            value: '${widget.favoriteCount}',
            icon: Icons.favorite_outline,
            color: AppConstants.secondaryColor,
          ),
          _buildStatCard(
            title: 'Account Status',
            value: 'Active',
            icon: Icons.verified_user_outlined,
            color: Colors.green,
          ),
        ],
      );
    }
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppConstants.cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppConstants.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppConstants.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  value,
                  style: const TextStyle(
                    color: AppConstants.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsRow() {
    final List<Map<String, dynamic>> actions = [
      {
        'label': 'Browse Catalog',
        'icon': Icons.search_rounded,
        'tabIndex': 1,
      },
      {
        'label': 'View My Cart',
        'icon': Icons.shopping_bag_outlined,
        'tabIndex': 2,
      },
      {
        'label': 'Track Orders',
        'icon': Icons.history_rounded,
        'tabIndex': 3,
      },
    ];

    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        itemBuilder: (context, index) {
          final act = actions[index];
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ActionChip(
              avatar: Icon(act['icon'] as IconData, color: AppConstants.primaryColor, size: 18),
              label: Text(act['label'] as String),
              onPressed: () {
                if (widget.onNavigate != null) {
                  widget.onNavigate!(act['tabIndex'] as int);
                }
              },
              backgroundColor: Colors.white,
              labelStyle: const TextStyle(
                color: AppConstants.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              elevation: 0,
              pressElevation: 0,
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecentShelf(bool isAdmin) {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_recentProducts.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppConstants.cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppConstants.softShadow,
        ),
        child: const Center(
          child: Text(
            'No products cataloged yet.',
            style: TextStyle(
              color: AppConstants.textSecondary,
              fontSize: 14,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 136,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _recentProducts.length,
        itemBuilder: (context, index) {
          final product = _recentProducts[index];
          final imgUrl = product.imageUrl != null && product.imageUrl!.isNotEmpty
              ? (product.imageUrl!.startsWith('http')
                  ? product.imageUrl!
                  : '${AppConstants.uploadsUrl}/${product.imageUrl}')
              : '';

          return Container(
            width: 280,
            margin: const EdgeInsets.only(right: 16, bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppConstants.cardColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: AppConstants.softShadow,
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _showProductDetails(product),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: imgUrl.isNotEmpty
                        ? Image.network(
                            imgUrl,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _recentPlaceholder(),
                          )
                        : _recentPlaceholder(),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => _showProductDetails(product),
                        child: Text(
                          product.name,
                          style: const TextStyle(
                            color: AppConstants.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₱${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppConstants.primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                      ),
                      if (!isAdmin) ...[
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: () => _instantAddToCart(product),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppConstants.primaryColor.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.add_shopping_cart_rounded, size: 12, color: AppConstants.primaryColor),
                                SizedBox(width: 4),
                                Text(
                                  'Add to Cart',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppConstants.primaryColor,
                                  ),
                                ),
                              ],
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
        },
      ),
    );
  }

  Widget _recentPlaceholder() {
    return Container(
      width: 80,
      height: 80,
      color: const Color(0xFFF1F5F9),
      child: const Icon(
        Icons.image_outlined,
        color: AppConstants.textLight,
        size: 24,
      ),
    );
  }
}
