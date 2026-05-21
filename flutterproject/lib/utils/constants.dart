import 'package:flutter/material.dart';

class AppConstants {
  // Base URLs
  static const String baseUrl = 'http://localhost:3000';
  static const String productsUrl = '$baseUrl/products';
  static const String categoriesUrl = '$baseUrl/categories';
  static const String loginUrl = '$baseUrl/login';
  static const String signupUrl = '$baseUrl/signup';
  static const String uploadsUrl = '$baseUrl/uploads';
  static const String cartUrl = '$baseUrl/cart';
  static const String ordersUrl = '$baseUrl/orders';
  static const String profileUrl = '$baseUrl/users/profile';

  // HSL curated harmonized color scheme (Material 3 style)
  static const Color primaryColor = Color(0xFF6366F1); // Elegant Indigo
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color secondaryColor = Color(0xFFEC4899); // Pastel Pink
  static const Color accentColor = Color(0xFF14B8A6); // Soft Teal
  static const Color backgroundColor = Color(0xFFF8FAFC); // Very Soft Slate Gray/White
  static const Color cardColor = Colors.white;
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textLight = Color(0xFF94A3B8);

  // Modern soft pastel gradients
  static const LinearGradient loginGradient = LinearGradient(
    colors: [
      Color(0xFFEEF2F6), // Very light soft blue-gray
      Color(0xFFE0E7FF), // Soft indigo
      Color(0xFFFDF2F8), // Soft pink highlight
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardPriceGradient = LinearGradient(
    colors: [
      Color(0xFF4F46E5), // Indigo
      Color(0xFFD946EF), // Fuchsia
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient headerGradient = LinearGradient(
    colors: [
      Color(0xFF6366F1), // Indigo
      Color(0xFFEC4899), // Pink
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Soft shadows
  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.04),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: Colors.black.withOpacity(0.02),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> premiumShadow = [
    BoxShadow(
      color: const Color(0xFF6366F1).withOpacity(0.12),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  static InputDecoration inputDecoration({required String hint, required IconData icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: textLight, fontSize: 14),
      prefixIcon: Icon(icon, color: primaryColor, size: 20),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Colors.redAccent, width: 2),
      ),
    );
  }
}
