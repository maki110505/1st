class CartItemModel {
  final int productId;
  int quantity;
  final String name;
  final double price;
  final String? imageUrl;
  final String? categoryName;

  CartItemModel({
    required this.productId,
    required this.quantity,
    required this.name,
    required this.price,
    this.imageUrl,
    this.categoryName,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      productId: json['product_id'] as int? ?? 0,
      quantity: json['quantity'] as int? ?? 1,
      name: json['name'] as String? ?? '',
      price: double.tryParse(json['price']?.toString() ?? '') ?? 0.0,
      imageUrl: json['image_url'] as String?,
      categoryName: json['category_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'quantity': quantity,
      'name': name,
      'price': price,
      'image_url': imageUrl,
      'category_name': categoryName,
    };
  }

  double get total => price * quantity;
}
