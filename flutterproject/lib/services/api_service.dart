import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.model.dart';
import '../models/category.model.dart';
import '../models/user.model.dart';
import '../utils/constants.dart';

class ApiService {
  // ─── Authentication Services ───────────────────────────────────────────────
  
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

  // ─── Categories Services ───────────────────────────────────────────────────
  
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

  // ─── Products CRUD Services ────────────────────────────────────────────────
  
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
  }) async {
    try {
      final request = http.MultipartRequest('PUT', Uri.parse('${AppConstants.productsUrl}/$id'));
      request.fields['name'] = name;
      request.fields['price'] = price.toString();
      request.fields['description'] = description;
      if (categoryId != null) {
        request.fields['category_id'] = categoryId.toString();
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
}
