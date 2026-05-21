import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/login_page.dart';
import 'screens/product_list_page.dart';
import 'screens/add_product_page.dart';
import 'screens/edit_product_page.dart';
import 'screens/home_tab.dart';
import 'screens/favorites_tab.dart';
import 'screens/control_center_tab.dart';
import 'screens/profile_tab.dart';
import 'screens/cart_tab.dart';
import 'screens/orders_tab.dart';
import 'models/product.model.dart';
import 'models/user.model.dart';
import 'services/api_service.dart';
import 'utils/constants.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  UserModel? _currentUser;
  bool _isAutoChecking = true;

  @override
  void initState() {
    super.initState();
    _checkAutoLogin();
  }

  Future<void> _checkAutoLogin() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isSaved = prefs.getBool('save_account') ?? false;
      final savedEmail = prefs.getString('saved_email') ?? '';
      final savedPassword = prefs.getString('saved_password') ?? '';

      if (isSaved && savedEmail.isNotEmpty && savedPassword.isNotEmpty) {
        final user = await ApiService.login(savedEmail, savedPassword);
        if (user != null && mounted) {
          setState(() {
            _currentUser = user;
          });
        }
      }
    } catch (e) {
      print('Auto login check failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isAutoChecking = false;
        });
      }
    }
  }

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    // Do not clear 'save_account' itself, just remove saved credentials if they logout manually
    await prefs.remove('saved_email');
    await prefs.remove('saved_password');
    await prefs.setBool('save_account', false);

    setState(() {
      _currentUser = null;
    });
  }

  void _updateUser(UserModel user) {
    setState(() {
      _currentUser = user;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PentaStock V3',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppConstants.backgroundColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppConstants.primaryColor,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: AppConstants.textPrimary,
        ),
      ),
      home: _isAutoChecking
          ? const Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppConstants.primaryColor),
                    SizedBox(height: 16),
                    Text(
                      'Restoring your session...',
                      style: TextStyle(
                        color: AppConstants.textSecondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : (_currentUser != null
              ? MainContainer(
                  currentUser: _currentUser!,
                  onLogout: _logout,
                  onUserUpdated: _updateUser,
                )
              : LoginPage(
                  onLoginSuccess: (user) {
                    setState(() {
                      _currentUser = user;
                    });
                  },
                )),
      routes: {
        '/add-product': (context) => const AddProductPage(),
        '/edit-product': (context) => const EditProductPage(),
      },
    );
  }
}

class MainContainer extends StatefulWidget {
  final UserModel currentUser;
  final VoidCallback onLogout;
  final Function(UserModel) onUserUpdated;

  const MainContainer({
    super.key,
    required this.currentUser,
    required this.onLogout,
    required this.onUserUpdated,
  });

  @override
  State<MainContainer> createState() => _MainContainerState();
}

class _MainContainerState extends State<MainContainer> {
  int _selectedIndex = 0;
  final List<ProductModel> _favoriteProducts = [];
  int _refreshTrigger = 0;
  int _cartCount = 0;

  @override
  void initState() {
    super.initState();
    _loadCartCount();
  }

  Future<void> _loadCartCount() async {
    if (widget.currentUser.role == 'customer') {
      try {
        final items = await ApiService.getCart(widget.currentUser.id);
        final count = items.fold(0, (sum, item) => sum + item.quantity);
        if (mounted) {
          setState(() {
            _cartCount = count;
          });
        }
      } catch (e) {
        print('Error loading cart count: $e');
      }
    }
  }

  void _toggleFavorite(ProductModel product) {
    setState(() {
      final index = _favoriteProducts.indexWhere((p) => p.id == product.id);
      if (index >= 0) {
        _favoriteProducts.removeAt(index);
        _showSnackBar('${product.name} removed from Favorites.');
      } else {
        _favoriteProducts.add(product);
        _showSnackBar('${product.name} bookmarked to Favorites.');
      }
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppConstants.accentColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _handleDelete(ProductModel product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Delete Product',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(
            'Are you sure you want to remove "${product.name}" from PentaStock?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(
                    color: AppConstants.textSecondary,
                    fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await ApiService.deleteProduct(product.id);
      if (success) {
        setState(() {
          _favoriteProducts.removeWhere((p) => p.id == product.id);
          _refreshTrigger++;
        });
        _showSnackBar('"${product.name}" has been deleted.');
      } else {
        _showSnackBar('Failed to delete product.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAdmin = widget.currentUser.role == 'admin';

    // Scaffold title depends on index and role
    final String appBarTitle;
    if (isAdmin) {
      switch (_selectedIndex) {
        case 0:
          appBarTitle = 'Dashboard';
          break;
        case 1:
          appBarTitle = 'Product Catalog';
          break;
        case 2:
          appBarTitle = 'Control Center';
          break;
        case 3:
          appBarTitle = 'User Profile';
          break;
        default:
          appBarTitle = 'PentaStock';
      }
    } else {
      switch (_selectedIndex) {
        case 0:
          appBarTitle = 'Dashboard';
          break;
        case 1:
          appBarTitle = 'Product Catalog';
          break;
        case 2:
          appBarTitle = 'Shopping Cart';
          break;
        case 3:
          appBarTitle = 'My Orders';
          break;
        case 4:
          appBarTitle = 'My Profile';
          break;
        default:
          appBarTitle = 'PentaStock';
      }
    }

    final List<Widget> tabs;
    if (isAdmin) {
      tabs = [
        HomeTab(
          key: ValueKey('home_tab_$_refreshTrigger'),
          currentUser: widget.currentUser,
          favoriteCount: _favoriteProducts.length,
        ),
        ProductListPage(
          key: ValueKey('product_list_$_refreshTrigger'),
          favoriteProducts: _favoriteProducts,
          onToggleFavorite: _toggleFavorite,
          isAdmin: true,
          currentUser: widget.currentUser,
          onCartUpdated: _loadCartCount,
          onEdit: (product) async {
            final updated = await Navigator.pushNamed(context, '/edit-product',
                arguments: product);
            if (updated == true) {
              setState(() {
                _refreshTrigger++;
              });
            }
          },
          onDelete: _handleDelete,
          onRefreshNeeded: () {
            setState(() {
              _refreshTrigger++;
            });
          },
        ),
        ControlCenterTab(
          key: ValueKey('control_center_$_refreshTrigger'),
          currentUser: widget.currentUser,
        ),
        ProfileTab(
          currentUser: widget.currentUser,
          onLogout: widget.onLogout,
          onProfileUpdated: widget.onUserUpdated,
        ),
      ];
    } else {
      tabs = [
        HomeTab(
          key: ValueKey('home_tab_$_refreshTrigger'),
          currentUser: widget.currentUser,
          favoriteCount: _favoriteProducts.length,
          onNavigate: (index) {
            setState(() {
              _selectedIndex = index;
              _refreshTrigger++;
            });
            _loadCartCount();
          },
          onCartUpdated: _loadCartCount,
        ),
        ProductListPage(
          key: ValueKey('product_list_$_refreshTrigger'),
          favoriteProducts: _favoriteProducts,
          onToggleFavorite: _toggleFavorite,
          isAdmin: false,
          currentUser: widget.currentUser,
          onCartUpdated: _loadCartCount,
          onEdit: (_) {},
          onDelete: (_) {},
          onRefreshNeeded: () {
            setState(() {
              _refreshTrigger++;
            });
          },
        ),
        CartTab(
          key: ValueKey('cart_tab_$_refreshTrigger'),
          currentUser: widget.currentUser,
          onCartChanged: () {
            _loadCartCount();
            setState(() {
              _refreshTrigger++;
            });
          },
        ),
        OrdersTab(
          key: ValueKey('orders_tab_$_refreshTrigger'),
          currentUser: widget.currentUser,
        ),
        ProfileTab(
          currentUser: widget.currentUser,
          onLogout: widget.onLogout,
          onProfileUpdated: widget.onUserUpdated,
        ),
      ];
    }

    final List<BottomNavigationBarItem> navItems;
    if (isAdmin) {
      navItems = const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_outlined),
          activeIcon: Icon(Icons.dashboard_rounded),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.inventory_2_outlined),
          activeIcon: Icon(Icons.inventory_2),
          label: 'Products',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.admin_panel_settings_outlined),
          activeIcon: Icon(Icons.admin_panel_settings_rounded),
          label: 'Console',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline_rounded),
          activeIcon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ];
    } else {
      navItems = [
        const BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_outlined),
          activeIcon: Icon(Icons.dashboard_rounded),
          label: 'Home',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.inventory_2_outlined),
          activeIcon: Icon(Icons.inventory_2),
          label: 'Products',
        ),
        BottomNavigationBarItem(
          icon: Badge(
            label: Text('$_cartCount'),
            isLabelVisible: _cartCount > 0,
            child: const Icon(Icons.shopping_cart_outlined),
          ),
          activeIcon: Badge(
            label: Text('$_cartCount'),
            isLabelVisible: _cartCount > 0,
            child: const Icon(Icons.shopping_cart),
          ),
          label: 'Cart',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.local_shipping_outlined),
          activeIcon: Icon(Icons.local_shipping),
          label: 'Orders',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.person_outline_rounded),
          activeIcon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ];
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appBarTitle,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: _selectedIndex == 1
            ? [
                IconButton(
                  icon: const Icon(Icons.refresh_rounded,
                      color: AppConstants.primaryColor),
                  onPressed: () {
                    setState(() {
                      _refreshTrigger++;
                    });
                  },
                ),
              ]
            : null,
      ),
      floatingActionButton:
          (_selectedIndex == 1 && widget.currentUser.role == 'admin')
              ? FloatingActionButton.extended(
                  onPressed: () async {
                    final added =
                        await Navigator.pushNamed(context, '/add-product');
                    if (added == true) {
                      setState(() {
                        _refreshTrigger++;
                      });
                    }
                  },
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text('Add Product',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.white)),
                  backgroundColor: AppConstants.primaryColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                )
              : null,
      body: IndexedStack(
        index: _selectedIndex,
        children: tabs,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              setState(() {
                _selectedIndex = index;
                _refreshTrigger++;
              });
              _loadCartCount();
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: AppConstants.primaryColor,
            unselectedItemColor: AppConstants.textLight,
            selectedLabelStyle:
                const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
            unselectedLabelStyle:
                const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
            elevation: 0,
            items: navItems,
          ),
        ),
      ),
    );
  }
}
