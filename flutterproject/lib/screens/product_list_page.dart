import 'package:flutter/material.dart';
import '../models/product.model.dart';
import '../models/user.model.dart';
import '../models/category.model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import '../widgets/product_card.dart';
import '../widgets/product_detail_modal.dart';

class ProductListPage extends StatefulWidget {
  final List<ProductModel> favoriteProducts;
  final Function(ProductModel) onToggleFavorite;
  final Function(ProductModel) onEdit;
  final Function(ProductModel) onDelete;
  final VoidCallback onRefreshNeeded;
  final bool isAdmin;
  final UserModel? currentUser;
  final VoidCallback? onCartUpdated;

  const ProductListPage({
    super.key,
    required this.favoriteProducts,
    required this.onToggleFavorite,
    required this.onEdit,
    required this.onDelete,
    required this.onRefreshNeeded,
    this.isAdmin = true,
    this.currentUser,
    this.onCartUpdated,
  });

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  List<ProductModel> _allProducts = [];
  List<ProductModel> _filteredProducts = [];
  List<CategoryModel> _categories = [];

  bool _isLoading = true;
  String _errorMessage = '';

  // Search & Filter State
  final _searchController = TextEditingController();
  int? _selectedCategoryId; // null = 'All'
  String _selectedSort =
      'newest'; // 'newest', 'price_asc', 'price_desc', 'name_asc'

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchInitialData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final products = await ApiService.getProducts();
      final categories = await ApiService.getCategories();

      if (mounted) {
        setState(() {
          _allProducts = products;
          _categories = categories;
          _applyFiltersAndSort();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Could not load items from the database';
          _isLoading = false;
        });
      }
    }
  }

  void _applyFiltersAndSort() {
    List<ProductModel> results = List.from(_allProducts);

    // 1. Search Query filter
    final query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      results = results.where((item) {
        return item.name.toLowerCase().contains(query) ||
            (item.description != null &&
                item.description!.toLowerCase().contains(query));
      }).toList();
    }

    // 2. Category filter
    if (_selectedCategoryId != null) {
      results = results
          .where((item) => item.categoryId == _selectedCategoryId)
          .toList();
    }

    // 3. Sorting
    if (_selectedSort == 'price_asc') {
      results.sort((a, b) => a.price.compareTo(b.price));
    } else if (_selectedSort == 'price_desc') {
      results.sort((a, b) => b.price.compareTo(a.price));
    } else if (_selectedSort == 'name_asc') {
      results
          .sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    } else {
      // 'newest' (ID descending)
      results.sort((a, b) => b.id.compareTo(a.id));
    }

    setState(() {
      _filteredProducts = results;
    });
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Sort Products By',
                style: TextStyle(
                  color: AppConstants.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _sortOptionTile('Newest First', 'newest', Icons.history),
              _sortOptionTile('Price: Low to High', 'price_asc',
                  Icons.arrow_upward_rounded),
              _sortOptionTile('Price: High to Low', 'price_desc',
                  Icons.arrow_downward_rounded),
              _sortOptionTile(
                  'Name: A to Z', 'name_asc', Icons.sort_by_alpha_rounded),
            ],
          ),
        );
      },
    );
  }

  Widget _sortOptionTile(String label, String value, IconData icon) {
    final isSelected = _selectedSort == value;
    return ListTile(
      leading: Icon(icon,
          color: isSelected
              ? AppConstants.primaryColor
              : AppConstants.textSecondary),
      title: Text(
        label,
        style: TextStyle(
          color:
              isSelected ? AppConstants.primaryColor : AppConstants.textPrimary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: AppConstants.primaryColor)
          : null,
      onTap: () {
        setState(() {
          _selectedSort = value;
          _applyFiltersAndSort();
        });
        Navigator.pop(context);
      },
    );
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
        builder: (context, scrollController) =>
            ProductDetailModal(
              product: product,
              currentUser: widget.currentUser,
            ),
      ),
    ).then((_) {
      if (widget.onCartUpdated != null) {
        widget.onCartUpdated!();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final favoriteIds = widget.favoriteProducts.map((p) => p.id).toSet();

    return RefreshIndicator(
      onRefresh: () async {
        await _fetchInitialData();
        widget.onRefreshNeeded();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Elegant Search and Sort Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppConstants.softShadow,
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => _applyFiltersAndSort(),
                      style: const TextStyle(
                          color: AppConstants.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: 'Search products...',
                        hintStyle: const TextStyle(
                            color: AppConstants.textLight, fontSize: 14),
                        prefixIcon: const Icon(Icons.search_rounded,
                            color: AppConstants.primaryColor, size: 22),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded,
                                    color: AppConstants.textSecondary,
                                    size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  _applyFiltersAndSort();
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 14, horizontal: 16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Sort Toggle trigger
                GestureDetector(
                  onTap: _showSortBottomSheet,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: AppConstants.softShadow,
                    ),
                    child: const Icon(
                      Icons.swap_vert_rounded,
                      color: AppConstants.primaryColor,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Horizontal category selection chips scroll
          _buildCategoryFilterRow(),
          const SizedBox(height: 8),
          // Product listing cards view
          Expanded(child: _buildProductList(favoriteIds)),
        ],
      ),
    );
  }

  Widget _buildCategoryFilterRow() {
    if (_categories.isEmpty && !_isLoading) return const SizedBox.shrink();

    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: _categories.length + 1,
        itemBuilder: (context, index) {
          final isAll = index == 0;
          final category = isAll ? null : _categories[index - 1];
          final catId = category?.id;
          final catName = isAll ? 'All Items' : category!.name;
          final isSelected = _selectedCategoryId == catId;

          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ChoiceChip(
              label: Text(catName),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedCategoryId = catId;
                    _applyFiltersAndSort();
                  });
                }
              },
              backgroundColor: Colors.white,
              selectedColor: AppConstants.primaryColor,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppConstants.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                fontSize: 13,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isSelected
                      ? AppConstants.primaryColor
                      : const Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
              elevation: 0,
              pressElevation: 0,
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductList(Set<int> favoriteIds) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off_rounded,
                  size: 64, color: Colors.redAccent),
              const SizedBox(height: 16),
              Text(
                _errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _fetchInitialData,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.primaryColor,
                  foregroundColor: Colors.white,
                ),
              )
            ],
          ),
        ),
      );
    }

    if (_filteredProducts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.search_off_rounded,
                  size: 72, color: AppConstants.textLight),
              const SizedBox(height: 16),
              const Text(
                'No Products Found',
                style: TextStyle(
                    color: AppConstants.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                _searchController.text.isNotEmpty
                    ? 'Try searching with another keyword.'
                    : 'No items in this category yet.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppConstants.textSecondary, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
      itemCount: _filteredProducts.length,
      itemBuilder: (context, index) {
        final product = _filteredProducts[index];
        final isFav = favoriteIds.contains(product.id);

        return ProductCard(
          product: product,
          isFavorite: isFav,
          onToggleFavorite: () => widget.onToggleFavorite(product),
          onEdit: () => widget.onEdit(product),
          onDelete: () => widget.onDelete(product),
          onTap: () => _showProductDetails(product),
          isAdmin: widget.isAdmin,
          onAddToCart: widget.currentUser == null ? null : () async {
            final success = await ApiService.addToCart(
              widget.currentUser!.id,
              product.id,
              1,
            );
            if (success) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('"${product.name}" added to cart.'),
                  backgroundColor: AppConstants.accentColor,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  duration: const Duration(seconds: 2),
                ),
              );
              if (widget.onCartUpdated != null) {
                widget.onCartUpdated!();
              }
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Failed to add item to cart.'),
                  backgroundColor: Colors.redAccent,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          },
        );
      },
    );
  }
}
