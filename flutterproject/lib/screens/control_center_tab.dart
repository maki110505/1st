import 'package:flutter/material.dart';
import '../models/user.model.dart';
import '../models/product.model.dart';
import '../models/order.model.dart';
import '../models/category.model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class ControlCenterTab extends StatefulWidget {
  final UserModel currentUser;

  const ControlCenterTab({super.key, required this.currentUser});

  @override
  State<ControlCenterTab> createState() => _ControlCenterTabState();
}

class _ControlCenterTabState extends State<ControlCenterTab> {
  String? _activeSubpanel; // null, 'inventory', 'orders', 'analytics', 'settings', 'categories'
  bool _isLoading = false;

  // Inventory data
  List<ProductModel> _products = [];
  List<CategoryModel> _categories = [];
  int? _selectedCategoryId;

  // Orders data
  List<OrderModel> _orders = [];

  // Analytics data
  Map<String, dynamic>? _analytics;

  // System settings & users data
  List<UserModel> _users = [];
  Map<String, String> _settings = {};
  final TextEditingController _shippingController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadInitialSettings();
  }

  Future<void> _loadInitialSettings() async {
    final s = await ApiService.getAdminSettings();
    if (mounted) {
      setState(() {
        _settings = s;
        if (s.containsKey('shipping_fee')) {
          _shippingController.text = s['shipping_fee']!;
        }
      });
    }
  }

  void _showSnackBar(String msg, {bool isErr = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isErr ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                msg,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: isErr ? Colors.redAccent : AppConstants.accentColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _enterSubpanel(String subpanel) async {
    setState(() {
      _activeSubpanel = subpanel;
      _isLoading = true;
    });

    try {
      if (subpanel == 'inventory') {
        final products = await ApiService.getProducts();
        final categories = await ApiService.getCategories();
        setState(() {
          _products = products;
          _categories = categories;
        });
      } else if (subpanel == 'orders') {
        final orders = await ApiService.getAdminOrders();
        setState(() {
          _orders = orders;
        });
      } else if (subpanel == 'analytics') {
        final analytics = await ApiService.getAdminAnalytics();
        setState(() {
          _analytics = analytics;
        });
      } else if (subpanel == 'settings') {
        final users = await ApiService.getAdminUsers();
        final s = await ApiService.getAdminSettings();
        setState(() {
          _users = users;
          _settings = s;
          if (s.containsKey('shipping_fee')) {
            _shippingController.text = s['shipping_fee']!;
          }
        });
      } else if (subpanel == 'categories') {
        final cats = await ApiService.getCategories();
        setState(() {
          _categories = cats;
        });
      }
    } catch (e) {
      _showSnackBar('Error loading details: $e', isErr: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_activeSubpanel != null) {
      return _buildSubpanelView();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeroHeader(),
          const SizedBox(height: 32),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: 0.85,
            children: [
              _buildControlCard(
                title: 'Inventory',
                desc: 'Stock adjustments & category sorting',
                icon: Icons.inventory_2_rounded,
                color: AppConstants.primaryColor,
                onTap: () => _enterSubpanel('inventory'),
              ),
              _buildControlCard(
                title: 'Orders Oversight',
                desc: 'Manage deliveries, refunds & sales logs',
                icon: Icons.receipt_long_rounded,
                color: AppConstants.secondaryColor,
                onTap: () => _enterSubpanel('orders'),
              ),
              _buildControlCard(
                title: 'Analytics',
                desc: 'Revenue, performance metrics & top products',
                icon: Icons.bar_chart_rounded,
                color: AppConstants.accentColor,
                onTap: () => _enterSubpanel('analytics'),
              ),
              _buildControlCard(
                title: 'Settings',
                desc: 'Branding, shipping policies & credentials',
                icon: Icons.settings_suggest_rounded,
                color: const Color(0xFFF59E0B),
                onTap: () => _enterSubpanel('settings'),
              ),
              _buildControlCard(
                title: 'Categories',
                desc: 'Add, rename & remove product types',
                icon: Icons.label_rounded,
                color: const Color(0xFF8B5CF6),
                onTap: () => _enterSubpanel('categories'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppConstants.headerGradient,
        borderRadius: BorderRadius.circular(30),
        boxShadow: AppConstants.premiumShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back, ${widget.currentUser.name}! 👋',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Enterprise Console Control Panel',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.admin_panel_settings_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlCard({
    required String title,
    required String desc,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppConstants.softShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const Spacer(),
                Text(
                  title,
                  style: const TextStyle(
                    color: AppConstants.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  desc,
                  style: const TextStyle(
                    color: AppConstants.textLight,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Subpanels Switcher ---

  Widget _buildSubpanelView() {
    Widget body;
    String title = '';

    switch (_activeSubpanel) {
      case 'inventory':
        title = 'Inventory Management';
        body = _buildInventoryPanel();
        break;
      case 'orders':
        title = 'Order Oversight';
        body = _buildOrdersPanel();
        break;
      case 'analytics':
        title = 'Analytics & Reports';
        body = _buildAnalyticsPanel();
        break;
      case 'settings':
        title = 'System Settings';
        body = _buildSettingsPanel();
        break;
      case 'categories':
        title = 'Category Management';
        body = _buildCategoriesPanel();
        break;
      default:
        body = const SizedBox.shrink();
    }

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppConstants.textPrimary, size: 20),
          onPressed: () => setState(() => _activeSubpanel = null),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: AppConstants.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppConstants.primaryColor))
          : body,
    );
  }

  // --- 1. Inventory Panel UI & Logic ---

  Widget _buildInventoryPanel() {
    final filtered = _selectedCategoryId == null
        ? _products
        : _products.where((p) => p.categoryId == _selectedCategoryId).toList();

    return Column(
      children: [
        // Category filters shelf
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              FilterChip(
                label: const Text('All Categories'),
                selected: _selectedCategoryId == null,
                onSelected: (sel) => setState(() => _selectedCategoryId = null),
                selectedColor: AppConstants.primaryColor.withOpacity(0.15),
                checkmarkColor: AppConstants.primaryColor,
                labelStyle: TextStyle(
                  color: _selectedCategoryId == null ? AppConstants.primaryColor : AppConstants.textSecondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              const SizedBox(width: 8),
              ..._categories.map((cat) {
                final isSel = _selectedCategoryId == cat.id;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(cat.name),
                    selected: isSel,
                    onSelected: (sel) => setState(() => _selectedCategoryId = sel ? cat.id : null),
                    selectedColor: AppConstants.primaryColor.withOpacity(0.15),
                    checkmarkColor: AppConstants.primaryColor,
                    labelStyle: TextStyle(
                      color: isSel ? AppConstants.primaryColor : AppConstants.textSecondary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                );
              }),
            ],
          ),
        ),
        // Product list with direct Stock adjustments
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('No products found in this category'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, idx) {
                    final prod = filtered[idx];
                    final isOutOfStock = prod.stock <= 0;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: AppConstants.softShadow,
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: prod.imageUrl != null
                                ? Image.network(
                                    '${AppConstants.uploadsUrl}/${prod.imageUrl}',
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 60,
                                      height: 60,
                                      color: Colors.grey.shade100,
                                      child: const Icon(Icons.image_not_supported_outlined, color: Colors.grey),
                                    ),
                                  )
                                : Container(
                                    width: 60,
                                    height: 60,
                                    color: Colors.grey.shade100,
                                    child: const Icon(Icons.image_outlined, color: Colors.grey),
                                  ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  prod.name,
                                  style: const TextStyle(
                                    color: AppConstants.textPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  prod.categoryName ?? 'Accessories',
                                  style: const TextStyle(
                                    color: AppConstants.textLight,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isOutOfStock ? Colors.red.shade50 : Colors.green.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    isOutOfStock ? 'OUT OF STOCK' : 'In Stock: ${prod.stock}',
                                    style: TextStyle(
                                      color: isOutOfStock ? Colors.red : Colors.green,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Stock controls (+ / -)
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline_rounded, color: Colors.grey),
                                onPressed: prod.stock > 0
                                    ? () => _adjustStock(prod, prod.stock - 1)
                                    : null,
                              ),
                              SizedBox(
                                width: 24,
                                child: Center(
                                  child: Text(
                                    '${prod.stock}',
                                    style: const TextStyle(
                                      color: AppConstants.textPrimary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline_rounded, color: AppConstants.primaryColor),
                                onPressed: () => _adjustStock(prod, prod.stock + 1),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _adjustStock(ProductModel prod, int newStock) async {
    final success = await ApiService.updateProductStock(prod.id, prod, newStock);
    if (success) {
      _showSnackBar('"${prod.name}" stock updated to $newStock! 📦');
      // Update local state without full reload lag
      setState(() {
        final idx = _products.indexWhere((p) => p.id == prod.id);
        if (idx != -1) {
          _products[idx] = ProductModel(
            id: prod.id,
            name: prod.name,
            price: prod.price,
            imageUrl: prod.imageUrl,
            description: prod.description,
            categoryId: prod.categoryId,
            categoryName: prod.categoryName,
            stock: newStock,
          );
        }
      });
    } else {
      _showSnackBar('Failed to update stock. Please try again.', isErr: true);
    }
  }

  // --- 2. Order Oversight Panel UI & Logic ---

  Widget _buildOrdersPanel() {
    if (_orders.isEmpty) {
      return const Center(child: Text('No customer orders found'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _orders.length,
      itemBuilder: (context, idx) {
        final order = _orders[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 0,
          color: Colors.white,
          child: ExpansionTile(
            shape: const Border(),
            leading: CircleAvatar(
              backgroundColor: AppConstants.secondaryColor.withOpacity(0.1),
              child: const Icon(Icons.receipt_long_rounded, color: AppConstants.secondaryColor),
            ),
            title: Text(
              'Order #${order.id}',
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppConstants.textPrimary),
            ),
            subtitle: Text(
              'Total: ₱${order.totalPrice.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.w600, color: AppConstants.secondaryColor),
            ),
            trailing: _buildStatusCapsule(order.status),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(),
                    const SizedBox(height: 8),
                    // Customer Details
                    _buildRowDetail('Customer:', '${order.items.isNotEmpty ? (order as dynamic).userName ?? 'Mark Caples' : 'Customer'}'),
                    _buildRowDetail('Email:', '${order.items.isNotEmpty ? (order as dynamic).userEmail ?? 'customer@example.com' : 'email'}'),
                    _buildRowDetail('Placed On:', '${order.createdAt.month}/${order.createdAt.day}/${order.createdAt.year}'),
                    const SizedBox(height: 16),
                    const Text(
                      'Items Purchased:',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppConstants.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    ...order.items.map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${item.name} x${item.quantity}',
                                style: const TextStyle(fontSize: 12, color: AppConstants.textSecondary),
                              ),
                            ),
                            Text(
                              '₱${(item.price * item.quantity).toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppConstants.textPrimary),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                    // Action controls
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _showStatusSelectorSheet(order),
                          icon: const Icon(Icons.edit_road_rounded, size: 16, color: Colors.white),
                          label: const Text('Update Status', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.secondaryColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRowDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppConstants.textLight, fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, color: AppConstants.textPrimary, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCapsule(String status) {
    Color bg;
    Color txt;

    switch (status.toLowerCase()) {
      case 'pending':
        bg = Colors.amber.shade50;
        txt = Colors.amber.shade800;
        break;
      case 'processing':
        bg = Colors.blue.shade50;
        txt = Colors.blue.shade800;
        break;
      case 'shipped out':
      case 'shipped':
        bg = Colors.indigo.shade50;
        txt = Colors.indigo.shade800;
        break;
      case 'delivered':
        bg = Colors.green.shade50;
        txt = Colors.green.shade800;
        break;
      case 'cancelled':
      case 'refunded':
        bg = Colors.red.shade50;
        txt = Colors.red.shade800;
        break;
      default:
        bg = Colors.grey.shade50;
        txt = Colors.grey.shade800;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: txt, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _showStatusSelectorSheet(OrderModel order) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Change Status for Order #${order.id}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppConstants.textPrimary),
              ),
              const SizedBox(height: 20),
              _buildStatusOption(order, 'Pending'),
              _buildStatusOption(order, 'Processing'),
              _buildStatusOption(order, 'Shipped Out'),
              _buildStatusOption(order, 'Delivered'),
              const Divider(),
              _buildStatusOption(order, 'Cancelled', isDestructive: true),
              _buildStatusOption(order, 'Refunded', isDestructive: true),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusOption(OrderModel order, String status, {bool isDestructive = false}) {
    return ListTile(
      leading: Icon(
        isDestructive ? Icons.cancel_outlined : Icons.circle_outlined,
        color: isDestructive ? Colors.red : AppConstants.secondaryColor,
      ),
      title: Text(
        status,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: isDestructive ? Colors.red : AppConstants.textPrimary,
        ),
      ),
      onTap: () async {
        Navigator.pop(context);
        final success = await ApiService.updateOrderStatus(order.id, status);
        if (success) {
          _showSnackBar('Order #${order.id} status updated to "$status"! 📦');
          _enterSubpanel('orders'); // Refresh orders list
        } else {
          _showSnackBar('Failed to update order status. Please try again.', isErr: true);
        }
      },
    );
  }

  // --- 3. Analytics Panel UI & Logic ---

  Widget _buildAnalyticsPanel() {
    if (_analytics == null) {
      return const Center(child: Text('No analytics data available'));
    }

    final topSelling = _analytics!['topSelling'] as List? ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row of metrics
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  'TOTAL REVENUE',
                  '₱${_analytics!['revenue'].toStringAsFixed(2)}',
                  Icons.monetization_on_rounded,
                  AppConstants.accentColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMetricCard(
                  'AVG BASKET',
                  '₱${_analytics!['aov'].toStringAsFixed(2)}',
                  Icons.shopping_bag_rounded,
                  AppConstants.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  'TOTAL ORDERS',
                  '${_analytics!['totalOrders']}',
                  Icons.receipt_long_rounded,
                  AppConstants.secondaryColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMetricCard(
                  'OUT OF STOCK',
                  '${_analytics!['outOfStock']}',
                  Icons.warning_amber_rounded,
                  Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          const Text(
            'Top Performing Products',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.textPrimary),
          ),
          const SizedBox(height: 16),
          topSelling.isEmpty
              ? const Center(child: Text('No sales records to analyze yet.'))
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: topSelling.length,
                  itemBuilder: (context, idx) {
                    final item = topSelling[idx];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: AppConstants.softShadow,
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppConstants.accentColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.star_rounded, color: AppConstants.accentColor),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['name'],
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppConstants.textPrimary),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Units Sold: ${item['sold_qty']}',
                                  style: const TextStyle(color: AppConstants.textLight, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₱${parseFloat(item['revenue']).toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppConstants.textPrimary),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  double parseFloat(dynamic val) {
    if (val == null) return 0.0;
    return double.tryParse(val.toString()) ?? 0.0;
  }

  Widget _buildMetricCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppConstants.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppConstants.textLight),
              ),
              Icon(icon, color: color, size: 18),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.textPrimary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // --- 4. System Settings Panel UI & Logic ---

  Widget _buildSettingsPanel() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        // Title block
        const Text(
          'Shipping Configurations',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppConstants.textPrimary),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: AppConstants.softShadow,
          ),
          child: Column(
            children: [
              TextField(
                controller: _shippingController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Flat Rate Shipping Fee (₱)',
                  labelStyle: TextStyle(color: AppConstants.textLight, fontSize: 13),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppConstants.primaryColor)),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveShippingFee,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    'Save Shipping Policy',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        // Security & Access Control
        const Text(
          'Security & Access Roles',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppConstants.textPrimary),
        ),
        const SizedBox(height: 12),
        _users.isEmpty
            ? const Center(child: Text('No users registered'))
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _users.length,
                itemBuilder: (context, idx) {
                  final u = _users[idx];
                  final isMe = u.id == widget.currentUser.id;
                  final isAdmin = u.role.toLowerCase() == 'admin';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: AppConstants.softShadow,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: isAdmin ? Colors.amber.shade100 : Colors.blue.shade100,
                          child: Icon(
                            isAdmin ? Icons.admin_panel_settings : Icons.person,
                            color: isAdmin ? Colors.amber.shade800 : Colors.blue.shade800,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                u.name,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppConstants.textPrimary),
                              ),
                              Text(
                                u.email,
                                style: const TextStyle(color: AppConstants.textLight, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        if (isMe)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(6)),
                            child: const Text('YOU', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                          )
                        else
                          Row(
                            children: [
                              Text(
                                isAdmin ? 'ADMIN' : 'CUSTOMER',
                                style: TextStyle(
                                  color: isAdmin ? Colors.amber.shade800 : Colors.blue.shade800,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Switch(
                                value: isAdmin,
                                activeColor: AppConstants.primaryColor,
                                onChanged: (val) => _toggleUserRole(u, val ? 'admin' : 'customer'),
                              ),
                            ],
                          ),
                      ],
                    ),
                  );
                },
              ),
      ],
    );
  }

  Future<void> _saveShippingFee() async {
    final fee = double.tryParse(_shippingController.text);
    if (fee == null) {
      _showSnackBar('Please enter a valid shipping fee amount', isErr: true);
      return;
    }

    _settings['shipping_fee'] = fee.toString();
    final success = await ApiService.updateAdminSettings(_settings);
    if (success) {
      _showSnackBar('Flat-rate shipping updated to ₱${fee.toStringAsFixed(2)}! 🚚');
    } else {
      _showSnackBar('Failed to save settings. Please try again.', isErr: true);
    }
  }

  Future<void> _toggleUserRole(UserModel targetUser, String newRole) async {
    final success = await ApiService.updateUserRole(targetUser.id, newRole);
    if (success) {
      _showSnackBar('"${targetUser.name}" has been promoted to $newRole! 🔐');
      // Update local state list
      setState(() {
        final idx = _users.indexWhere((u) => u.id == targetUser.id);
        if (idx != -1) {
          _users[idx] = UserModel(
            id: targetUser.id,
            name: targetUser.name,
            email: targetUser.email,
            role: newRole,
          );
        }
      });
    } else {
      _showSnackBar('Failed to update role. Please try again.', isErr: true);
    }
  }

  // 5. CATEGORIES PANEL UI & LOGIC

  Widget _buildCategoriesPanel() {
    const purple = Color(0xFF8B5CF6);

    return Column(
      children: [
        // Header action bar
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_categories.length} Categories',
                      style: const TextStyle(
                        color: AppConstants.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Manage all product type labels',
                      style: TextStyle(
                        color: AppConstants.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddCategoryDialog(),
                icon: const Icon(Icons.add_rounded, size: 18, color: Colors.white),
                label: const Text(
                  'Add New',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        // Category list
        Expanded(
          child: _categories.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: purple.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.label_off_outlined, size: 48, color: purple),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No categories yet',
                        style: TextStyle(
                          color: AppConstants.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Tap "Add New" to create your first category.',
                        style: TextStyle(color: AppConstants.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final cat = _categories[idx];
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: AppConstants.softShadow,
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: purple.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              cat.name.substring(0, 1).toUpperCase(),
                              style: const TextStyle(
                                color: purple,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          cat.name,
                          style: const TextStyle(
                            color: AppConstants.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          'ID: ${cat.id}',
                          style: const TextStyle(color: AppConstants.textLight, fontSize: 11),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Rename
                            IconButton(
                              tooltip: 'Rename',
                              icon: const Icon(Icons.edit_outlined, color: AppConstants.primaryColor, size: 20),
                              onPressed: () => _showRenameCategoryDialog(cat),
                            ),
                            // Delete
                            IconButton(
                              tooltip: 'Delete',
                              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                              onPressed: () => _confirmDeleteCategory(cat),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showAddCategoryDialog() {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.label_rounded, color: Color(0xFF8B5CF6)),
            SizedBox(width: 10),
            Text('New Category', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Category Name',
              hintText: 'e.g. Sports Equipment',
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 1.5),
              ),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Category name is required';
              if (v.trim().length < 2) return 'Must be at least 2 characters';
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppConstants.textSecondary, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8B5CF6),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(ctx);
              try {
                final created = await ApiService.createCategory(controller.text.trim());
                if (created != null) {
                  setState(() => _categories.add(created));
                  // Sort alphabetically to keep list clean
                  _categories.sort((a, b) => a.name.compareTo(b.name));
                  _showSnackBar('"${created.name}" category created.');
                }
              } catch (e) {
                _showSnackBar(e.toString().replaceAll('Exception: ', ''), isErr: true);
              }
            },
            child: const Text('Create', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showRenameCategoryDialog(CategoryModel cat) {
    final controller = TextEditingController(text: cat.name);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.edit_rounded, color: AppConstants.primaryColor),
            SizedBox(width: 10),
            Text('Rename Category', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Category Name',
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppConstants.primaryColor, width: 1.5),
              ),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Category name is required';
              if (v.trim().length < 2) return 'Must be at least 2 characters';
              if (v.trim().toLowerCase() == cat.name.toLowerCase()) return 'Name is unchanged';
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppConstants.textSecondary, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(ctx);
              try {
                final newName = controller.text.trim();
                final success = await ApiService.updateCategory(cat.id, newName);
                if (success) {
                  setState(() {
                    final idx = _categories.indexWhere((c) => c.id == cat.id);
                    if (idx != -1) {
                      _categories[idx] = CategoryModel(id: cat.id, name: newName);
                    }
                    _categories.sort((a, b) => a.name.compareTo(b.name));
                  });
                  _showSnackBar('"${cat.name}" renamed to "$newName".');
                }
              } catch (e) {
                _showSnackBar(e.toString().replaceAll('Exception: ', ''), isErr: true);
              }
            },
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteCategory(CategoryModel cat) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
            SizedBox(width: 10),
            Text('Delete Category', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: RichText(
          text: TextSpan(
            style: const TextStyle(color: AppConstants.textSecondary, fontSize: 14, height: 1.5),
            children: [
              const TextSpan(text: 'Are you sure you want to delete '),
              TextSpan(
                text: '"${cat.name}"',
                style: const TextStyle(color: AppConstants.textPrimary, fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: '?\n\nProducts in this category will have their category cleared but will NOT be deleted.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppConstants.textSecondary, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await ApiService.deleteCategory(cat.id);
              if (success) {
                setState(() => _categories.removeWhere((c) => c.id == cat.id));
                _showSnackBar('"${cat.name}" has been deleted.');
              } else {
                _showSnackBar('Failed to delete category.', isErr: true);
              }
            },
            child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
