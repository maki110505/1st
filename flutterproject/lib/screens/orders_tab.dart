import 'package:flutter/material.dart';
import '../models/order.model.dart';
import '../models/user.model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class OrdersTab extends StatefulWidget {
  final UserModel currentUser;

  const OrdersTab({super.key, required this.currentUser});

  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  List<OrderModel> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  String _formatDate(DateTime dt) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final mStr = months[dt.month - 1];
    final hr = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final minStr = dt.minute.toString().padLeft(2, '0');
    return '$mStr ${dt.day}, ${dt.year} • $hr:$minStr $ampm';
  }

  Future<void> _loadOrders() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final orders = await ApiService.getOrders(widget.currentUser.id);
      if (mounted) {
        setState(() {
          _orders = orders;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showOrderTracking(OrderModel order) async {
    // Show full details with items & stepper inside a bottom sheet
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => OrderTrackingSheet(
          order: order,
          currentUser: widget.currentUser,
          scrollController: scrollController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadOrders,
            child: _orders.isEmpty
                ? _buildEmptyOrdersView()
                : ListView.builder(
                    padding: const EdgeInsets.all(24),
                    itemCount: _orders.length,
                    itemBuilder: (context, index) {
                      final order = _orders[index];
                      final dateStr = _formatDate(order.createdAt);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: AppConstants.softShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Order #${order.id}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                    color: AppConstants.textPrimary,
                                  ),
                                ),
                                _buildStatusBadge(order.status),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              dateStr,
                              style: const TextStyle(
                                color: AppConstants.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Divider(height: 1, color: Color(0xFFE2E8F0)),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Total Amount',
                                      style: TextStyle(
                                        color: AppConstants.textSecondary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '₱${order.totalPrice.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        color: AppConstants.primaryColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ],
                                ),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppConstants.primaryColor.withOpacity(0.08),
                                    foregroundColor: AppConstants.primaryColor,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  ),
                                  onPressed: () => _showOrderTracking(order),
                                  icon: const Icon(Icons.local_shipping_outlined, size: 16),
                                  label: const Text(
                                    'Track Status',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color fg;

    switch (status.toLowerCase()) {
      case 'pending':
        bg = Colors.amber.shade50;
        fg = Colors.amber.shade800;
        break;
      case 'processing':
        bg = Colors.blue.shade50;
        fg = Colors.blue.shade800;
        break;
      case 'shipped':
        bg = Colors.purple.shade50;
        fg = Colors.purple.shade800;
        break;
      case 'delivered':
        bg = Colors.green.shade50;
        fg = Colors.green.shade800;
        break;
      default:
        bg = Colors.grey.shade100;
        fg = Colors.grey.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEmptyOrdersView() {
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
                Icons.receipt_long_outlined,
                size: 64,
                color: AppConstants.primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No Orders Yet',
              style: TextStyle(
                color: AppConstants.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your shopping orders and invoices will appear here once you place a checkout!',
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
}

class OrderTrackingSheet extends StatefulWidget {
  final OrderModel order;
  final UserModel currentUser;
  final ScrollController scrollController;

  const OrderTrackingSheet({
    super.key,
    required this.order,
    required this.currentUser,
    required this.scrollController,
  });

  @override
  State<OrderTrackingSheet> createState() => _OrderTrackingSheetState();
}

class _OrderTrackingSheetState extends State<OrderTrackingSheet> {
  OrderModel? _fullOrder;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    try {
      final details = await ApiService.getOrderDetails(widget.order.id, widget.currentUser.id);
      if (mounted) {
        setState(() {
          _fullOrder = details;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppConstants.backgroundColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Track Order #${widget.order.id}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textPrimary,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _fullOrder == null
                    ? const Center(child: Text('Failed to load tracking information.'))
                    : ListView(
                        controller: widget.scrollController,
                        padding: const EdgeInsets.all(24),
                        children: [
                          // 1. Progress Stepper card
                          _buildStepperCard(_fullOrder!.status),
                          const SizedBox(height: 24),
                          // 2. Order summary title
                          const Text(
                            'Order Summary',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppConstants.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // 3. List of products
                          ..._fullOrder!.items.map((item) => _buildOrderItemTile(item)),
                          const SizedBox(height: 24),
                          // 4. Payment breakdown
                          _buildPaymentBreakdownCard(_fullOrder!.totalPrice),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepperCard(String status) {
    // Stepper levels: Pending, Processing, Shipped, Delivered
    final statuses = ['Pending', 'Processing', 'Shipped', 'Delivered'];
    final labels = ['Order Placed', 'Processing', 'Shipped Out', 'Delivered'];
    final descriptions = [
      'We have received your order request.',
      'Our team is packing and verifying details.',
      'Parcel has been dispatched to sorting hub.',
      'Order has reached destination safely.'
    ];

    int activeIndex = 0;
    final normalized = status.toLowerCase();
    if (normalized == 'pending') {
      activeIndex = 0;
    } else if (normalized == 'processing') {
      activeIndex = 1;
    } else if (normalized == 'shipped') {
      activeIndex = 2;
    } else if (normalized == 'delivered') {
      activeIndex = 3;
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppConstants.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(4, (index) {
          final isCompleted = index < activeIndex;
          final isActive = index == activeIndex;
          final isPending = index > activeIndex;

          Color lineCol = isCompleted ? AppConstants.primaryColor : const Color(0xFFE2E8F0);
          Color circleBg = isActive
              ? AppConstants.primaryColor
              : (isCompleted ? AppConstants.primaryColor : Colors.white);
          Color circleBorder = isActive
              ? AppConstants.primaryColor
              : (isCompleted ? AppConstants.primaryColor : const Color(0xFFCBD5E1));
          Color textCol = isPending ? AppConstants.textLight : AppConstants.textPrimary;

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stepper Line and Circles Column
                Column(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: circleBg,
                        border: Border.all(color: circleBorder, width: 2),
                        shape: BoxShape.circle,
                      ),
                      child: isCompleted
                          ? const Icon(Icons.check, size: 14, color: Colors.white)
                          : (isActive
                              ? const Center(
                                  child: SizedBox(
                                    width: 8,
                                    height: 8,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  ),
                                )
                              : null),
                    ),
                    if (index < 3)
                      Expanded(
                        child: Container(
                          width: 2.5,
                          color: lineCol,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 16),
                // Stepper details description
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          labels[index],
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: textCol,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          descriptions[index],
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isPending ? AppConstants.textLight : AppConstants.textSecondary,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildOrderItemTile(OrderItemModel item) {
    final imgUrl = item.imageUrl != null && item.imageUrl!.isNotEmpty
        ? (item.imageUrl!.startsWith('http')
            ? item.imageUrl!
            : '${AppConstants.uploadsUrl}/${item.imageUrl}')
        : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppConstants.softShadow,
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: imgUrl.isNotEmpty
                ? Image.network(
                    imgUrl,
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _recentPlaceholder(),
                  )
                : _recentPlaceholder(),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppConstants.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '₱${item.price.toStringAsFixed(2)} × ${item.quantity}',
                  style: const TextStyle(
                    color: AppConstants.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '₱${(item.price * item.quantity).toStringAsFixed(2)}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: AppConstants.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentBreakdownCard(double total) {
    final double ship = 49.0;
    final double sub = total - ship;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppConstants.softShadow,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subtotal', style: TextStyle(color: AppConstants.textSecondary, fontSize: 13)),
              Text('₱${sub.toStringAsFixed(2)}', style: const TextStyle(color: AppConstants.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Shipping Fee', style: TextStyle(color: AppConstants.textSecondary, fontSize: 13)),
              Text('₱${ship.toStringAsFixed(2)}', style: const TextStyle(color: AppConstants.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Paid Amount', style: TextStyle(color: AppConstants.textPrimary, fontWeight: FontWeight.bold, fontSize: 14)),
              Text(
                '₱${total.toStringAsFixed(2)}',
                style: const TextStyle(color: AppConstants.secondaryColor, fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _recentPlaceholder() {
    return Container(
      width: 52,
      height: 52,
      color: const Color(0xFFF1F5F9),
      child: const Icon(
        Icons.image_outlined,
        color: AppConstants.textLight,
        size: 20,
      ),
    );
  }
}
