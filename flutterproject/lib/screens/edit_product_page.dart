import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import '../models/product.model.dart';
import '../models/category.model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class EditProductPage extends StatefulWidget {
  const EditProductPage({super.key});

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();

  late ProductModel _product;
  List<CategoryModel> _categories = [];
  int? _selectedCategoryId;
  
  XFile? _newImage;
  Uint8List? _newImageBytes;
  
  bool _initialized = false;
  bool _isLoadingCategories = true;
  bool _isSubmitting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _product = ModalRoute.of(context)!.settings.arguments as ProductModel;
      _nameController.text = _product.name;
      _priceController.text = _product.price.toString();
      _descriptionController.text = _product.description ?? '';
      _selectedCategoryId = _product.categoryId;
      _initialized = true;
      _fetchCategories();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _fetchCategories() async {
    try {
      final list = await ApiService.getCategories();
      setState(() {
        _categories = list;
        _isLoadingCategories = false;
        // Verify selected category ID exists in fetched categories, if not fallback
        if (list.isNotEmpty && _selectedCategoryId == null) {
          _selectedCategoryId = list.first.id;
        }
      });
    } catch (e) {
      setState(() => _isLoadingCategories = false);
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _newImage = image;
        _newImageBytes = bytes;
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final success = await ApiService.updateProduct(
      id: _product.id,
      name: _nameController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      description: _descriptionController.text.trim(),
      categoryId: _selectedCategoryId,
      newImageBytes: _newImageBytes,
      newImageName: _newImage?.name,
    );

    if (success) {
      _showSnackBar('Product updated successfully! ✅');
      if (mounted) Navigator.pop(context, true);
    } else {
      _showSnackBar('Failed to update product. Please try again.', isError: true);
      setState(() => _isSubmitting = false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : AppConstants.accentColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  String _imageUrl(String? imageFilename) {
    if (imageFilename == null || imageFilename.isEmpty) return '';
    if (imageFilename.startsWith('http')) return imageFilename;
    return '${AppConstants.uploadsUrl}/$imageFilename';
  }

  @override
  Widget build(BuildContext context) {
    final currentImageUrl = _imageUrl(_product.imageUrl);

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text('Edit Product Details', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: AppConstants.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Photo selector container
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: AppConstants.softShadow,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: _newImageBytes != null
                        ? Image.memory(
                            _newImageBytes!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          )
                        : currentImageUrl.isNotEmpty
                            ? Image.network(
                                currentImageUrl,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorBuilder: (_, __, ___) => _imagePlaceholder(),
                              )
                            : _imagePlaceholder(),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.swap_horiz, color: AppConstants.primaryColor),
                label: Text(
                  _newImageBytes != null ? 'Change selected photo' : 'Tap photo or click here to upload new',
                  style: const TextStyle(color: AppConstants.primaryColor),
                ),
              ),
              const SizedBox(height: 24),
              // Fields Inputs
              TextFormField(
                controller: _nameController,
                style: const TextStyle(color: AppConstants.textPrimary, fontSize: 14, fontWeight: FontWeight.w500),
                decoration: _inputDecoration('Product Title', Icons.title_rounded),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Product name is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: AppConstants.textPrimary, fontSize: 14, fontWeight: FontWeight.w500),
                decoration: _inputDecoration('Price (₱)', Icons.attach_money_rounded),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Price is required';
                  if (double.tryParse(v.trim()) == null) return 'Enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Category Selection Dropdown
              _isLoadingCategories
                  ? const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
                  : DropdownButtonFormField<int>(
                      value: _selectedCategoryId,
                      style: const TextStyle(color: AppConstants.textPrimary, fontSize: 14, fontWeight: FontWeight.w500),
                      decoration: _inputDecoration('Product Category', Icons.category_outlined),
                      items: _categories.map((cat) {
                        return DropdownMenuItem<int>(
                          value: cat.id,
                          child: Text(cat.name),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedCategoryId = val;
                        });
                      },
                    ),
              const SizedBox(height: 16),
              // Description textarea
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                style: const TextStyle(color: AppConstants.textPrimary, fontSize: 14, fontWeight: FontWeight.w500),
                decoration: _inputDecoration('Detailed Description', Icons.description_outlined),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Description is required' : null,
              ),
              const SizedBox(height: 32),
              // Submission Button
              Container(
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: AppConstants.headerGradient,
                  boxShadow: AppConstants.premiumShadow,
                ),
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          'Save Changes',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppConstants.textSecondary, fontSize: 13),
      prefixIcon: Icon(icon, color: AppConstants.primaryColor, size: 20),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: AppConstants.primaryColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFF1F5F9),
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: AppConstants.textLight,
          size: 48,
        ),
      ),
    );
  }
}
