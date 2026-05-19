import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/login_page.dart';
import 'screens/product_list_page.dart';
import 'screens/add_product_page.dart';
import 'screens/edit_product_page.dart';
import 'screens/home_tab.dart';
import 'screens/favorites_tab.dart';
import 'screens/profile_tab.dart';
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

  const MainContainer({
    super.key,
    required this.currentUser,
    required this.onLogout,
  });

  @override
  State<MainContainer> createState() => _MainContainerState();
}

class _MainContainerState extends State<MainContainer> {
  int _selectedIndex = 0;
  final List<ProductModel> _favoriteProducts = [];
  final GlobalKey<_MainContainerState> _scaffoldKey =
      GlobalKey<_MainContainerState>();

  // Create a key to communicate product listing updates
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();

  // We maintain a list key or state helper to trigger reloads
  int _refreshTrigger = 0;

  void _toggleFavorite(ProductModel product) {
    setState(() {
      final index = _favoriteProducts.indexWhere((p) => p.id == product.id);
      if (index >= 0) {
        _favoriteProducts.removeAt(index);
        _showSnackBar('${product.name} removed from Favorites.');
      } else {
        _favoriteProducts.add(product);
        _showSnackBar('${product.name} bookmarked to Favorites! ❤');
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
        // Also remove from favorites if it was favorited
        setState(() {
          _favoriteProducts.removeWhere((p) => p.id == product.id);
          _refreshTrigger++; // force reload
        });
        _showSnackBar('"${product.name}" has been deleted.');
      } else {
        _showSnackBar('Failed to delete product.');
      }
    }
  }

  void _showSnackBarMsg(String msg, {bool isErr = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isErr ? Colors.redAccent : AppConstants.accentColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold title depends on index
    final String appBarTitle;
    switch (_selectedIndex) {
      case 0:
        appBarTitle = 'Dashboard';
        break;
      case 1:
        appBarTitle = 'Product Catalog';
        break;
      case 2:
        appBarTitle = 'My Favorites';
        break;
      case 3:
        appBarTitle = 'User Settings';
        break;
      default:
        appBarTitle = 'PentaStock';
    }

    final tabs = [
      HomeTab(
        key: ValueKey('home_tab_$_refreshTrigger'),
        currentUser: widget.currentUser,
        favoriteCount: _favoriteProducts.length,
      ),
      ProductListPage(
        key: ValueKey('product_list_$_refreshTrigger'),
        favoriteProducts: _favoriteProducts,
        onToggleFavorite: _toggleFavorite,
        isAdmin: widget.currentUser.role == 'admin',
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
      FavoritesTab(
        favoriteProducts: _favoriteProducts,
        onToggleFavorite: _toggleFavorite,
        isAdmin: widget.currentUser.role == 'admin',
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
      ),
      ProfileTab(
        currentUser: widget.currentUser,
        onLogout: widget.onLogout,
      ),
    ];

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
            onTap: (index) => setState(() => _selectedIndex = index),
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: AppConstants.primaryColor,
            unselectedItemColor: AppConstants.textLight,
            selectedLabelStyle:
                const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
            unselectedLabelStyle:
                const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
            elevation: 0,
            items: const [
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
                icon: Icon(Icons.favorite_border_rounded),
                activeIcon: Icon(Icons.favorite_rounded),
                label: 'Favorites',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded),
                activeIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
