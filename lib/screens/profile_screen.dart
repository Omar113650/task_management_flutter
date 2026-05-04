import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/app_colors.dart';
import '../services/auth_service.dart';
import '../widgets/custom_widgets.dart';
import '../models/user_model.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>(); 
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isEditing = false;
  bool _isLoading = false;

  final _authService = AuthService();
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  late UserModel _userModel;

  @override
  void initState() {
    super.initState();

    final currentUser = _auth.currentUser!;

    _userModel = UserModel(
      uid: currentUser.uid,
      name: currentUser.displayName ?? '',
      email: currentUser.email ?? '',
      phone: '',
      photoUrl: '',
    );

    _nameController.text = _userModel.name;
    _phoneController.text = _userModel.phone;

    _loadUserDataInBackground();
  }

  Future<void> _loadUserDataInBackground() async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(_userModel.uid)
          .get()
          .timeout(const Duration(seconds: 10));

      if (doc.exists && doc.data() != null && mounted) {
        final model = UserModel.fromMap(doc.data()!);
        setState(() {
          _userModel = model;
          _nameController.text = model.name;
          _phoneController.text = model.phone;
        });
      } else if (!doc.exists) {
        await _firestore
            .collection('users')
            .doc(_userModel.uid)
            .set(_userModel.toMap());
      }
    } catch (_) {}
  }

  Future<void> _save() async {
  
    if (!_formKey.currentState!.validate()) return;

    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    setState(() => _isLoading = true);

    try {
      await _firestore.collection('users').doc(uid).update({
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
      });

      await _auth.currentUser?.updateDisplayName(_nameController.text.trim());

      if (mounted) {
        setState(() {
          _isLoading = false;
          _isEditing = false;
          _userModel = UserModel(
            uid: _userModel.uid,
            name: _nameController.text.trim(),
            email: _userModel.email,
            phone: _phoneController.text.trim(),
            photoUrl: '',
          );
        });

        _showSnack('Profile updated successfully', Colors.green);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showSnack('Error while saving data', Colors.red);
      }
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  Widget _buildAvatar() {
    final name = _userModel.name.isNotEmpty ? _userModel.name : 'U';

    return CircleAvatar(
      radius: 50,
      backgroundColor: AppColors.primary,
      child: Text(
        name[0].toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 36,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text(
          'Profile',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
           
              if (_isEditing) {
                _nameController.text = _userModel.name;
                _phoneController.text = _userModel.phone;
                _formKey.currentState?.reset();
              }
              setState(() => _isEditing = !_isEditing);
            },
            child: Text(
              _isEditing ? 'Cancel' : 'Edit',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Center(child: _buildAvatar()),
              const SizedBox(height: 12),

              Text(
                _userModel.name.isNotEmpty ? _userModel.name : 'User',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                _userModel.email,
                style: const TextStyle(color: AppColors.textGrey),
              ),

              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    // Full Name مع validation
                    _ProfileField(
                      label: 'Full Name',
                      icon: Icons.person_outline,
                      controller: _nameController,
                      isEditing: _isEditing,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Name is required';
                        }
                        if (v.trim().length < 2) {
                          return 'Name must be at least 2 characters';
                        }
                        if (!RegExp(
                          r'^[a-zA-Z\u0600-\u06FF\s]+$',
                        ).hasMatch(v.trim())) {
                          return 'Name must contain letters only';
                        }
                        return null;
                      },
                    ),
                    const Divider(height: 24),

                 
                    _ProfileField(
                      label: 'Email',
                      icon: Icons.email_outlined,
                      controller: TextEditingController(text: _userModel.email),
                      isEditing: false,
                    ),
                    const Divider(height: 24),

                    _ProfileField(
                      label: 'Phone',
                      icon: Icons.phone_outlined,
                      controller: _phoneController,
                      isEditing: _isEditing,
                      keyboardType: TextInputType.phone,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Phone is required';
                        }
                        if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(v.trim())) {
                          return 'Enter a valid phone number (10-15 digits)';
                        }
                        return null;
                      },
                    ),
                    const Divider(height: 24),

                    _ProfileField(
                      label: 'Role',
                      icon: Icons.badge_outlined,
                      controller: TextEditingController(text: _userModel.role),
                      isEditing: false,
                    ),
                  ],
                ),
              ),

              if (_isEditing) ...[
                const SizedBox(height: 20),
                CustomButton(
                  text: 'Save Changes',
                  onTap: _save,
                  isLoading: _isLoading,
                ),
              ],

              const SizedBox(height: 20),

              GestureDetector(
                onTap: () async {
                  await _authService.logout();
                  if (!mounted) return;
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.logout, color: Colors.red),
                      SizedBox(width: 12),
                      Text(
                        'Logout',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Spacer(),
                      Icon(Icons.chevron_right, color: Colors.red),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}

class _ProfileField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final bool isEditing;
  final String? Function(String?)? validator; 
  final TextInputType? keyboardType; 

  const _ProfileField({
    required this.label,
    required this.icon,
    required this.controller,
    required this.isEditing,
    this.validator,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: AppColors.textGrey, fontSize: 11),
              ),
              const SizedBox(height: 4),
              isEditing
                  ? TextFormField(
                      controller: controller,
                      keyboardType: keyboardType,
                      validator: validator,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        errorStyle: TextStyle(fontSize: 11),
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    )
                  : Text(
                      controller.text.isNotEmpty ? controller.text : '—',
                      style: const TextStyle(fontSize: 14),
                    ),
            ],
          ),
        ),
      ],
    );
  }
}
