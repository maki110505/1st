import 'package:flutter/material.dart';
import '../models/product.model.dart';
import '../models/user.model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import '../widgets/product_detail_modal.dart';

class HomeTab extends StatefulWidget {
  final UserModel? currentUser;
  final int favoriteCount;

  const HomeTab({
    super.key,
    required this.currentUser,
    required this.favoriteCount,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  List<ProductModel> _recentProducts = [];
  int _totalProducts = 0;
  int _totalCategories = 0;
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

      if (mounted) {
        setState(() {
          _totalProducts = products.length;
          _totalCategories = categories.length;
          // Sort or take 5 most recent items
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
        builder: (context, scrollController) => ProductDetailModal(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName = widget.currentUser?.name ?? 'Mark Caples';
    final userEmail = widget.currentUser?.email ?? 'test@example.com';

    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Welcome Card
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
                            const Text(
                              'Welcome back, 👋',
                              style: TextStyle(
                                color: Color(0xFFE0E7FF),
                                fontSize: 14,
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
            const SizedBox(height: 32),
            // Statistics Label
            const Text(
              'Business Overview',
              style: TextStyle(
                color: AppConstants.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 16),
            // Stats Grid
            GridView.count(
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
                  title: 'My Favorites',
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
            ),
            const SizedBox(height: 32),
            // Recent Products Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Additions',
                  style: TextStyle(
                    color: AppConstants.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                if (_recentProducts.isNotEmpty)
                  const Icon(Icons.arrow_forward_rounded, color: AppConstants.primaryColor),
              ],
            ),
            const SizedBox(height: 16),
            // Recent Products shelf
            _buildRecentShelf(),
          ],
        ),
      ),
    );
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
              Text(
                title,
                style: const TextStyle(
                  color: AppConstants.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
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
                  style: TextStyle(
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

  Widget _buildRecentShelf() {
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
      height: 120,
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

          return GestureDetector(
            onTap: () => _showProductDetails(product),
            child: Container(
              width: 260,
              margin: const EdgeInsets.only(right: 16, bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppConstants.cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppConstants.softShadow,
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: imgUrl.isNotEmpty
                        ? Image.network(
                            imgUrl,
                            width: 68,
                            height: 68,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _recentPlaceholder(),
                          )
                        : _recentPlaceholder(),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          product.name,
                          style: const TextStyle(
                            color: AppConstants.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '₱${product.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: AppConstants.primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _recentPlaceholder() {
    return Container(
      width: 68,
      height: 68,
      color: const Color(0xFFF1F5F9),
      child: const Icon(
        Icons.image_outlined,
        color: AppConstants.textLight,
        size: 24,
      ),
    );
  }
}
