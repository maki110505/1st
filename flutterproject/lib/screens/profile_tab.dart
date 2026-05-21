import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class ProfileTab extends StatefulWidget {
  final UserModel? currentUser;
  final VoidCallback onLogout;
  final Function(UserModel) onProfileUpdated;

  const ProfileTab({
    super.key,
    required this.currentUser,
    required this.onLogout,
    required this.onProfileUpdated,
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
      await prefs.remove('saved_email');
      await prefs.remove('saved_password');
    } else if (widget.currentUser != null) {
      // If toggle turned on, we could save the current credentials if we have them cached
    }
    setState(() {
      _saveAccount = value;
    });
  }

  void _showEditProfileDialog() {
    if (widget.currentUser == null) return;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: AppConstants.backgroundColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(32),
              topRight: Radius.circular(32),
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            child: EditProfileForm(
              currentUser: widget.currentUser!,
              onSave: (updated) {
                widget.onProfileUpdated(updated);
                _showSuccessSnackBar('Account details updated successfully.');
              },
            ),
          ),
        ),
      ),
    );
  }

  void _showSuccessSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppConstants.accentColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.currentUser?.name ?? 'Mark Caples';
    final email = widget.currentUser?.email ?? 'test@example.com';
    final role = widget.currentUser?.role ?? 'customer';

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
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: role == 'admin' ? Colors.red.shade50 : Colors.indigo.shade50,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    role.toUpperCase(),
                    style: TextStyle(
                      color: role == 'admin' ? Colors.red.shade800 : Colors.indigo.shade800,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // Configuration Label
          const Text(
            'Account Administration',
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
                // Manage Account profile edit item
                ListTile(
                  leading: const Icon(Icons.person_outline_rounded, color: AppConstants.primaryColor),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  title: const Text(
                    'Manage Account Info',
                    style: TextStyle(
                      color: AppConstants.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  subtitle: const Text(
                    'Update your name, email address, and password credentials.',
                    style: TextStyle(color: AppConstants.textSecondary, fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppConstants.textLight),
                  onTap: _showEditProfileDialog,
                ),
                const Divider(height: 1, indent: 20, endIndent: 20, color: Color(0xFFE2E8F0)),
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
                  leading: const Icon(Icons.info_outline_rounded, color: AppConstants.accentColor),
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

class EditProfileForm extends StatefulWidget {
  final UserModel currentUser;
  final Function(UserModel) onSave;

  const EditProfileForm({
    super.key,
    required this.currentUser,
    required this.onSave,
  });

  @override
  State<EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends State<EditProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentUser.name);
    _emailController = TextEditingController(text: widget.currentUser.email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final updated = await ApiService.updateProfile(
        userId: widget.currentUser.id,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.isNotEmpty ? _passwordController.text : null,
      );

      if (updated != null && mounted) {
        // If password is updated, we can also update local password states in shared preferences
        if (_passwordController.text.isNotEmpty) {
          final prefs = await SharedPreferences.getInstance();
          if (prefs.getBool('save_account') ?? false) {
            await prefs.setString('saved_email', _emailController.text.trim());
            await prefs.setString('saved_password', _passwordController.text);
          }
        }
        widget.onSave(updated);
        Navigator.pop(context);
      } else {
        setState(() {
          _isSaving = false;
          _errorMessage = 'Failed to update details. Check values.';
        });
      }
    } catch (e) {
      setState(() {
        _isSaving = false;
        _errorMessage = e.toString().replaceAll('Exception:', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Edit Profile Info',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textPrimary,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          const SizedBox(height: 24),
          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _errorMessage!,
                style: TextStyle(color: Colors.red.shade800, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
            const SizedBox(height: 16),
          ],
          // Name Field
          const Text(
            'Full Name',
            style: TextStyle(fontWeight: FontWeight.bold, color: AppConstants.textPrimary, fontSize: 14),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _nameController,
            decoration: AppConstants.inputDecoration(
              hint: 'Enter your full name',
              icon: Icons.person_outlined,
            ),
            validator: (val) => val == null || val.trim().isEmpty ? 'Name is required' : null,
          ),
          const SizedBox(height: 18),
          // Email Field
          const Text(
            'Email Address',
            style: TextStyle(fontWeight: FontWeight.bold, color: AppConstants.textPrimary, fontSize: 14),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: AppConstants.inputDecoration(
              hint: 'Enter email address',
              icon: Icons.email_outlined,
            ),
            validator: (val) {
              if (val == null || val.trim().isEmpty) return 'Email is required';
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(val.trim())) return 'Invalid email format';
              return null;
            },
          ),
          const SizedBox(height: 18),
          // Password Fields Divider
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          const SizedBox(height: 18),
          // Password Field
          const Text(
            'New Password (Leave blank to keep current)',
            style: TextStyle(fontWeight: FontWeight.bold, color: AppConstants.textPrimary, fontSize: 14),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _passwordController,
            obscureText: true,
            decoration: AppConstants.inputDecoration(
              hint: 'Enter new password',
              icon: Icons.lock_outlined,
            ),
            validator: (val) {
              if (val != null && val.isNotEmpty && val.length < 6) {
                return 'Password must be at least 6 characters long';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          // Confirm Password Field
          const Text(
            'Confirm New Password',
            style: TextStyle(fontWeight: FontWeight.bold, color: AppConstants.textPrimary, fontSize: 14),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _confirmController,
            obscureText: true,
            decoration: AppConstants.inputDecoration(
              hint: 'Retype new password',
              icon: Icons.lock_outlined,
            ),
            validator: (val) {
              if (_passwordController.text.isNotEmpty && val != _passwordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),
          const SizedBox(height: 28),
          // Save Button
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 0,
            ),
            onPressed: _isSaving ? null : _submitForm,
            child: _isSaving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                  )
                : const Text(
                    'Save Profile Changes',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
          ),
        ],
      ),
    );
  }
}
