import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.model.dart';
import '../models/category.model.dart';
import '../models/user.model.dart';
import '../models/cart_item.model.dart';
import '../models/order.model.dart';
import '../utils/constants.dart';

class ApiService {
  // AUTHENTICATION SERVICES
  
  static Future<UserModel?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(AppConstants.loginUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['user'] != null) {
          return UserModel.fromJson(data['user']);
        }
      }
      return null;
    } catch (e) {
      print('Login error: $e');
      throw Exception('Could not connect to the backend server.');
    }
  }

  static Future<UserModel?> signup(String email, String password, String name) async {
    try {
      final response = await http.post(
        Uri.parse(AppConstants.signupUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password, 'name': name}),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['user'] != null) {
          return UserModel.fromJson(data['user']);
        }
      } else {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Signup failed');
      }
      return null;
    } catch (e) {
      print('Signup error: $e');
      rethrow;
    }
  }

  // CATEGORIES SERVICES
  
  static Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await http.get(Uri.parse(AppConstants.categoriesUrl));
      if (response.statusCode == 200) {
        final List list = jsonDecode(response.body);
        return list.map((item) => CategoryModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('GetCategories error: $e');
      return [];
    }
  }

  static Future<CategoryModel?> createCategory(String name) async {
    try {
      final response = await http.post(
        Uri.parse(AppConstants.categoriesUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name}),
      );
      if (response.statusCode == 201) {
        return CategoryModel.fromJson(jsonDecode(response.body));
      }
      final err = jsonDecode(response.body);
      throw Exception(err['message'] ?? 'Failed to create category');
    } catch (e) {
      print('CreateCategory error: $e');
      rethrow;
    }
  }

  static Future<bool> updateCategory(int id, String name) async {
    try {
      final response = await http.put(
        Uri.parse('${AppConstants.categoriesUrl}/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name}),
      );
      if (response.statusCode == 200) return true;
      final err = jsonDecode(response.body);
      throw Exception(err['message'] ?? 'Failed to update category');
    } catch (e) {
      print('UpdateCategory error: $e');
      rethrow;
    }
  }

  static Future<bool> deleteCategory(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${AppConstants.categoriesUrl}/$id'),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('DeleteCategory error: $e');
      return false;
    }
  }

  // PRODUCTS CRUD SERVICES
  
  static Future<List<ProductModel>> getProducts() async {
    try {
      final response = await http.get(Uri.parse(AppConstants.productsUrl));
      if (response.statusCode == 200) {
        final List list = jsonDecode(response.body);
        return list.map((item) => ProductModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('GetProducts error: $e');
      throw Exception('Failed to connect to the server');
    }
  }

  static Future<bool> addProduct({
    required String name,
    required double price,
    required String description,
    required int? categoryId,
    required List<int> imageBytes,
    required String imageName,
  }) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(AppConstants.productsUrl));
      request.fields['name'] = name;
      request.fields['price'] = price.toString();
      request.fields['description'] = description;
      if (categoryId != null) {
        request.fields['category_id'] = categoryId.toString();
      }

      request.files.add(http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: imageName,
      ));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      return response.statusCode == 201;
    } catch (e) {
      print('AddProduct error: $e');
      return false;
    }
  }

  static Future<bool> updateProduct({
    required int id,
    required String name,
    required double price,
    required String description,
    required int? categoryId,
    List<int>? newImageBytes,
    String? newImageName,
    int? stock,
  }) async {
    try {
      final request = http.MultipartRequest('PUT', Uri.parse('${AppConstants.productsUrl}/$id'));
      request.fields['name'] = name;
      request.fields['price'] = price.toString();
      request.fields['description'] = description;
      if (categoryId != null) {
        request.fields['category_id'] = categoryId.toString();
      }
      if (stock != null) {
        request.fields['stock'] = stock.toString();
      }

      if (newImageBytes != null && newImageName != null) {
        request.files.add(http.MultipartFile.fromBytes(
          'image',
          newImageBytes,
          filename: newImageName,
        ));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      return response.statusCode == 200;
    } catch (e) {
      print('UpdateProduct error: $e');
      return false;
    }
  }

  static Future<bool> deleteProduct(int id) async {
    try {
      final response = await http.delete(Uri.parse('${AppConstants.productsUrl}/$id'));
      return response.statusCode == 200;
    } catch (e) {
      print('DeleteProduct error: $e');
      return false;
    }
  }

  // CART SERVICES

  static Future<List<CartItemModel>> getCart(int userId) async {
    try {
      final response = await http.get(Uri.parse('${AppConstants.cartUrl}?userId=$userId'));
      if (response.statusCode == 200) {
        final List list = jsonDecode(response.body);
        return list.map((item) => CartItemModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('GetCart error: $e');
      return [];
    }
  }

  static Future<bool> addToCart(int userId, int productId, int quantity) async {
    try {
      final response = await http.post(
        Uri.parse(AppConstants.cartUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'productId': productId,
          'quantity': quantity,
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      print('AddToCart error: $e');
      return false;
    }
  }

  static Future<bool> updateCartQuantity(int userId, int productId, int quantity) async {
    try {
      final response = await http.put(
        Uri.parse(AppConstants.cartUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'productId': productId,
          'quantity': quantity,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('UpdateCartQuantity error: $e');
      return false;
    }
  }

  static Future<bool> removeFromCart(int userId, int productId) async {
    try {
      final response = await http.delete(
        Uri.parse(AppConstants.cartUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'productId': productId,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('RemoveFromCart error: $e');
      return false;
    }
  }

  static Future<bool> clearCart(int userId) async {
    try {
      final response = await http.delete(
        Uri.parse('${AppConstants.cartUrl}/clear'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': userId}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('ClearCart error: $e');
      return false;
    }
  }

  // ORDER SERVICES

  static Future<List<OrderModel>> getOrders(int userId) async {
    try {
      final response = await http.get(Uri.parse('${AppConstants.ordersUrl}?userId=$userId'));
      if (response.statusCode == 200) {
        final List list = jsonDecode(response.body);
        return list.map((item) => OrderModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('GetOrders error: $e');
      return [];
    }
  }

  static Future<OrderModel?> getOrderDetails(int orderId, int userId) async {
    try {
      final response = await http.get(Uri.parse('${AppConstants.ordersUrl}/$orderId?userId=$userId'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return OrderModel.fromJson(data);
      }
      return null;
    } catch (e) {
      print('GetOrderDetails error: $e');
      return null;
    }
  }

  static Future<bool> placeOrder(int userId, double totalPrice) async {
    try {
      final response = await http.post(
        Uri.parse(AppConstants.ordersUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'totalPrice': totalPrice,
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      print('PlaceOrder error: $e');
      return false;
    }
  }

  // PROFILE SERVICES

  static Future<UserModel?> updateProfile({
    required int userId,
    required String name,
    required String email,
    String? password,
  }) async {
    try {
      final body = {
        'userId': userId,
        'name': name,
        'email': email,
      };
      if (password != null && password.isNotEmpty) {
        body['password'] = password;
      }

      final response = await http.put(
        Uri.parse(AppConstants.profileUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['user'] != null) {
          return UserModel.fromJson(data['user']);
        }
      } else {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Failed to update profile');
      }
      return null;
    } catch (e) {
      print('UpdateProfile error: $e');
      rethrow;
    }
  }

  static Future<List<OrderModel>> getAdminOrders() async {
    try {
      final response = await http.get(Uri.parse('${AppConstants.baseUrl}/admin/orders'));
      if (response.statusCode == 200) {
        final List list = jsonDecode(response.body);
        return list.map((item) => OrderModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('GetAdminOrders error: $e');
      return [];
    }
  }

  static Future<bool> updateOrderStatus(int id, String status) async {
    try {
      final response = await http.put(
        Uri.parse('${AppConstants.baseUrl}/admin/orders/$id/status'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': status}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('UpdateOrderStatus error: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getAdminAnalytics() async {
    try {
      final response = await http.get(Uri.parse('${AppConstants.baseUrl}/admin/analytics'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('GetAdminAnalytics error: $e');
      return null;
    }
  }

  static Future<List<UserModel>> getAdminUsers() async {
    try {
      final response = await http.get(Uri.parse('${AppConstants.baseUrl}/admin/users'));
      if (response.statusCode == 200) {
        final List list = jsonDecode(response.body);
        return list.map((item) => UserModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('GetAdminUsers error: $e');
      return [];
    }
  }

  static Future<bool> updateUserRole(int targetUserId, String role) async {
    try {
      final response = await http.put(
        Uri.parse('${AppConstants.baseUrl}/admin/users/$targetUserId/role'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'role': role}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('UpdateUserRole error: $e');
      return false;
    }
  }

  static Future<Map<String, String>> getAdminSettings() async {
    try {
      final response = await http.get(Uri.parse('${AppConstants.baseUrl}/admin/settings'));
      if (response.statusCode == 200) {
        final Map<String, dynamic> raw = jsonDecode(response.body);
        final Map<String, String> settings = {};
        raw.forEach((key, value) {
          settings[key] = value.toString();
        });
        return settings;
      }
      return {};
    } catch (e) {
      print('GetAdminSettings error: $e');
      return {};
    }
  }

  static Future<bool> updateAdminSettings(Map<String, String> settings) async {
    try {
      final response = await http.put(
        Uri.parse('${AppConstants.baseUrl}/admin/settings'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(settings),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('UpdateAdminSettings error: $e');
      return false;
    }
  }

  static Future<bool> updateProductStock(int id, ProductModel product, int stock) async {
    return updateProduct(
      id: id,
      name: product.name,
      price: product.price,
      description: product.description ?? '',
      categoryId: product.categoryId,
      stock: stock,
    );
  }
}
