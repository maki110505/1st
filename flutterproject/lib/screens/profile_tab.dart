import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.model.dart';
import '../utils/constants.dart';

class ProfileTab extends StatefulWidget {
  final UserModel? currentUser;
  final VoidCallback onLogout;

  const ProfileTab({
    super.key,
    required this.currentUser,
    required this.onLogout,
  });

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  bool _saveAccount = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _saveAccount = prefs.getBool('save_account') ?? false;
      });
    }
  }

  Future<void> _toggleSaveAccount(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('save_account', value);
    if (!value) {
      // Clear saved email and password if disabled
      await prefs.remove('saved_email');
      await prefs.remove('saved_password');
    }
    setState(() {
      _saveAccount = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.currentUser?.name ?? 'Mark Caples';
    final email = widget.currentUser?.email ?? 'test@example.com';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Profile Card Header
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppConstants.cardColor,
              borderRadius: BorderRadius.circular(28),
              boxShadow: AppConstants.softShadow,
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: AppConstants.primaryColor.withOpacity(0.1),
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      color: AppConstants.primaryColor,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppConstants.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppConstants.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // Configuration Label
          const Text(
            'Settings',
            style: TextStyle(
              color: AppConstants.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          // Settings Options
          Container(
            decoration: BoxDecoration(
              color: AppConstants.cardColor,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppConstants.softShadow,
            ),
            child: Column(
              children: [
                // Save Account Session persistence toggle
                SwitchListTile(
                  activeColor: AppConstants.primaryColor,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  title: const Text(
                    'Save Account',
                    style: TextStyle(
                      color: AppConstants.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  subtitle: const Text(
                    'Keep me logged in so I do not need to sign in next time.',
                    style: TextStyle(color: AppConstants.textSecondary, fontSize: 12),
                  ),
                  value: _saveAccount,
                  onChanged: _toggleSaveAccount,
                ),
                const Divider(height: 1, indent: 20, endIndent: 20, color: Color(0xFFE2E8F0)),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  title: const Text(
                    'App Version',
                    style: TextStyle(
                      color: AppConstants.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  trailing: const Text(
                    'v3.0.0 (Premium)',
                    style: TextStyle(
                      color: AppConstants.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          // Logout Button
          ElevatedButton.icon(
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout_outlined, color: Colors.white),
            label: const Text(
              'Sign Out',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }
}
