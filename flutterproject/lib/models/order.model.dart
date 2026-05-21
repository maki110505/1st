class OrderItemModel {
  final int productId;
  final int quantity;
  final double price;
  final String name;
  final String? imageUrl;

  OrderItemModel({
    required this.productId,
    required this.quantity,
    required this.price,
    required this.name,
    this.imageUrl,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      productId: json['product_id'] as int? ?? 0,
      quantity: json['quantity'] as int? ?? 1,
      price: double.tryParse(json['price']?.toString() ?? '') ?? 0.0,
      name: json['name'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
    );
  }
}

class OrderModel {
  final int id;
  final double totalPrice;
  final String status;
  final DateTime createdAt;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
    required this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    var rawItems = json['items'] as List? ?? [];
    List<OrderItemModel> itemList = rawItems
        .map((i) => OrderItemModel.fromJson(i as Map<String, dynamic>))
        .toList();

    return OrderModel(
      id: json['id'] as int? ?? 0,
      totalPrice: double.tryParse(json['total_price']?.toString() ?? '') ?? 0.0,
      status: json['status'] as String? ?? 'Pending',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String).toLocal()
          : DateTime.now(),
      items: itemList,
    );
  }
}
