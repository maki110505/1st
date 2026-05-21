class ProductModel {
  final int id;
  final String name;
  final double price;
  final String? imageUrl;
  final String? description;
  final int? categoryId;
  final String? categoryName;
  final int stock;

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl,
    this.description,
    this.categoryId,
    this.categoryName,
    this.stock = 10,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // Parse price dynamically supporting String, double, and int formats
    double parsedPrice = 0.0;
    if (json['price'] != null) {
      parsedPrice = double.tryParse(json['price'].toString()) ?? 0.0;
    }

    return ProductModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? 'No Name',
      price: parsedPrice,
      imageUrl: json['image_url'] as String?,
      description: json['description'] as String?,
      categoryId: json['category_id'] as int?,
      categoryName: json['category_name'] as String?,
      stock: json['stock'] as int? ?? 10,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'image_url': imageUrl,
      'description': description,
      'category_id': categoryId,
      'category_name': categoryName,
      'stock': stock,
    };
  }
}
