// // lib/screens/profile_screen.dart

// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:image_picker/image_picker.dart';
// import '../constants/app_colors.dart';
// import '../services/auth_service.dart';
// import '../widgets/custom_widgets.dart';
// import '../models/user_model.dart';
// import 'login_screen.dart';

// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({super.key});

//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }

// class _ProfileScreenState extends State<ProfileScreen> {
//   final _nameController = TextEditingController();
//   final _phoneController = TextEditingController();
//   bool _isEditing = false;
//   bool _isLoading = false;
//   bool _isUploadingPhoto = false;

//   final _authService = AuthService();
//   final _auth = FirebaseAuth.instance;
//   final _firestore = FirebaseFirestore.instance;
//   final _storage = FirebaseStorage.instance;
//   final _picker = ImagePicker();

//   UserModel? _userModel;

//   @override
//   void initState() {
//     super.initState();
//     _loadUserData();
//   }

//   // ─── تحميل بيانات المستخدم ─────────────────────────────────────────────────
//   Future<void> _loadUserData() async {
//     final currentUser = _auth.currentUser;
//     if (currentUser == null) return;

//     try {
//       final doc = await _firestore
//           .collection('users')
//           .doc(currentUser.uid)
//           .get()
//           .timeout(const Duration(seconds: 10));

//       if (doc.exists && doc.data() != null) {
//         // ✅ Document موجود → استخدم Firestore
//         final model = UserModel.fromMap(doc.data()!);
//         if (mounted) {
//           setState(() {
//             _userModel = model;
//             _nameController.text = model.name;
//             _phoneController.text = model.phone;
//           });
//         }
//       } else {
//         // ✅ Document مش موجود → استخدم Firebase Auth وانشئ document
//         final fallback = UserModel(
//           uid: currentUser.uid,
//           name: currentUser.displayName ?? '',
//           email: currentUser.email ?? '',
//           photoUrl: currentUser.photoURL ?? '',
//         );

//         await _firestore
//             .collection('users')
//             .doc(currentUser.uid)
//             .set(fallback.toMap());

//         if (mounted) {
//           setState(() {
//             _userModel = fallback;
//             _nameController.text = fallback.name;
//             _phoneController.text = fallback.phone;
//           });
//         }
//       }
//     } catch (e) {
//       // ✅ حتى لو فشل Firestore، اعرض الصفحة ببيانات Auth
//       if (mounted) {
//         final fallback = UserModel(
//           uid: currentUser.uid,
//           name: currentUser.displayName ?? '',
//           email: currentUser.email ?? '',
//           photoUrl: currentUser.photoURL ?? '',
//         );
//         setState(() {
//           _userModel = fallback;
//           _nameController.text = fallback.name;
//           _phoneController.text = fallback.phone;
//         });

//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('تعذر تحميل البيانات: $e'),
//             backgroundColor: Colors.orange,
//           ),
//         );
//       }
//     }
//   }

//   // ─── رفع الصورة ────────────────────────────────────────────────────────────
//   Future<void> _pickAndUploadPhoto() async {
//     final uid = _auth.currentUser?.uid;
//     if (uid == null) return;

//     final XFile? picked = await _picker.pickImage(
//       source: ImageSource.gallery,
//       imageQuality: 75,
//       maxWidth: 512,
//     );
//     if (picked == null) return;

//     setState(() => _isUploadingPhoto = true);

//     try {
//       final file = File(picked.path);

//       final ref = _storage.ref().child('profile_photos/$uid.jpg');
//       await ref.putFile(file);
//       final downloadUrl = await ref.getDownloadURL();

//       await _firestore.collection('users').doc(uid).update({
//         'photoUrl': downloadUrl,
//       });

//       await _auth.currentUser?.updatePhotoURL(downloadUrl);

//       if (mounted) {
//         setState(() {
//           _userModel = UserModel(
//             uid: _userModel!.uid,
//             name: _userModel!.name,
//             email: _userModel!.email,
//             phone: _userModel!.phone,
//             photoUrl: downloadUrl,
//             role: _userModel!.role,
//             projectId: _userModel!.projectId,
//           );
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('تم تحديث الصورة بنجاح ✅'),
//             backgroundColor: Colors.green,
//           ),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('فشل رفع الصورة: $e'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _isUploadingPhoto = false);
//     }
//   }

//   // ─── حفظ التعديلات ─────────────────────────────────────────────────────────
//   Future<void> _save() async {
//     final uid = _auth.currentUser?.uid;
//     if (uid == null) return;

//     setState(() => _isLoading = true);

//     try {
//       await _firestore.collection('users').doc(uid).update({
//         'name': _nameController.text.trim(),
//         'phone': _phoneController.text.trim(),
//       });

//       await _auth.currentUser?.updateDisplayName(_nameController.text.trim());

//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//           _isEditing = false;
//           _userModel = UserModel(
//             uid: _userModel!.uid,
//             name: _nameController.text.trim(),
//             email: _userModel!.email,
//             phone: _phoneController.text.trim(),
//             photoUrl: _userModel!.photoUrl,
//             role: _userModel!.role,
//             projectId: _userModel!.projectId,
//           );
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('تم تحديث البيانات بنجاح ✅'),
//             backgroundColor: Colors.green,
//           ),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('حدث خطأ: $e'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }

//   // ─── Avatar Widget ──────────────────────────────────────────────────────────
//   Widget _buildAvatar() {
//     final photoUrl = _userModel?.photoUrl ?? '';
//     final name = _userModel?.name ?? _auth.currentUser?.displayName ?? 'U';

//     return Stack(
//       children: [
//         CircleAvatar(
//           radius: 50,
//           backgroundColor: AppColors.primaryLight,
//           backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
//           child: photoUrl.isEmpty
//               ? Text(
//                   name[0].toUpperCase(),
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 36,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 )
//               : null,
//         ),
//         if (_isEditing)
//           Positioned(
//             bottom: 0,
//             right: 0,
//             child: GestureDetector(
//               onTap: _isUploadingPhoto ? null : _pickAndUploadPhoto,
//               child: Container(
//                 width: 32,
//                 height: 32,
//                 decoration: BoxDecoration(
//                   color: AppColors.primary,
//                   shape: BoxShape.circle,
//                   border: Border.all(color: Colors.white, width: 2),
//                 ),
//                 child: _isUploadingPhoto
//                     ? const Padding(
//                         padding: EdgeInsets.all(6),
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: Colors.white,
//                         ),
//                       )
//                     : const Icon(Icons.camera_alt, color: Colors.white, size: 16),
//               ),
//             ),
//           ),
//       ],
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final email = _userModel?.email ?? _auth.currentUser?.email ?? '';
//     final name = _userModel?.name ?? _auth.currentUser?.displayName ?? 'User';
//     final role = _userModel?.role ?? '';

//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F5F5),
//       appBar: AppBar(
//         automaticallyImplyLeading: false,
//         backgroundColor: AppColors.background,
//         title: const Text(
//           'Profile',
//           style: TextStyle(
//               color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => setState(() => _isEditing = !_isEditing),
//             child: Text(
//               _isEditing ? 'Cancel' : 'Edit',
//               style: const TextStyle(color: Colors.white),
//             ),
//           ),
//         ],
//         elevation: 0,
//       ),
//       body: _userModel == null
//           ? const Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 children: [
//                   // ── Avatar ──
//                   Center(child: _buildAvatar()),
//                   const SizedBox(height: 12),

//                   Text(
//                     name,
//                     style: const TextStyle(
//                         fontSize: 20, fontWeight: FontWeight.bold),
//                   ),
//                   Text(
//                     email,
//                     style: const TextStyle(color: AppColors.textGrey),
//                   ),
//                   if (role.isNotEmpty) ...[
//                     const SizedBox(height: 4),
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 12, vertical: 4),
//                       decoration: BoxDecoration(
//                         color: AppColors.primaryLight.withOpacity(0.2),
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Text(
//                         role,
//                         style: TextStyle(
//                             color: AppColors.primary,
//                             fontSize: 12,
//                             fontWeight: FontWeight.w600),
//                       ),
//                     ),
//                   ],

//                   const SizedBox(height: 24),

//                   // ── Info Card ──
//                   Container(
//                     padding: const EdgeInsets.all(20),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     child: Column(
//                       children: [
//                         _ProfileField(
//                           label: 'Full Name',
//                           icon: Icons.person_outline,
//                           controller: _nameController,
//                           isEditing: _isEditing,
//                         ),
//                         const Divider(height: 24),
//                         _ProfileField(
//                           label: 'Email',
//                           icon: Icons.email_outlined,
//                           controller: TextEditingController(text: email),
//                           isEditing: false,
//                         ),
//                         const Divider(height: 24),
//                         _ProfileField(
//                           label: 'Phone',
//                           icon: Icons.phone_outlined,
//                           controller: _phoneController,
//                           isEditing: _isEditing,
//                           hint: 'Add phone number',
//                         ),
//                         const Divider(height: 24),
//                         _ProfileField(
//                           label: 'Role',
//                           icon: Icons.badge_outlined,
//                           controller: TextEditingController(text: role),
//                           isEditing: false,
//                         ),
//                       ],
//                     ),
//                   ),

//                   if (_isEditing) ...[
//                     const SizedBox(height: 20),
//                     CustomButton(
//                       text: 'Save Changes',
//                       onTap: _save,
//                       isLoading: _isLoading,
//                     ),
//                   ],

//                   const SizedBox(height: 20),

//                   // ── Logout ──
//                   GestureDetector(
//                     onTap: () async {
//                       await _authService.logout();
//                       if (!mounted) return;
//                       Navigator.pushReplacement(
//                         context,
//                         MaterialPageRoute(builder: (_) => const LoginScreen()),
//                       );
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(16),
//                       ),
//                       child: const Row(
//                         children: [
//                           Icon(Icons.logout, color: Colors.red, size: 22),
//                           SizedBox(width: 12),
//                           Text('Logout',
//                               style: TextStyle(
//                                   color: Colors.red,
//                                   fontWeight: FontWeight.w500)),
//                           Spacer(),
//                           Icon(Icons.chevron_right, color: Colors.red),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//     );
//   }

//   @override
//   void dispose() {
//     _nameController.dispose();
//     _phoneController.dispose();
//     super.dispose();
//   }
// }

// // ─── Profile Field Widget ───────────────────────────────────────────────────
// class _ProfileField extends StatelessWidget {
//   final String label;
//   final IconData icon;
//   final TextEditingController controller;
//   final bool isEditing;
//   final String? hint;

//   const _ProfileField({
//     required this.label,
//     required this.icon,
//     required this.controller,
//     required this.isEditing,
//     this.hint,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         Icon(icon, color: AppColors.primary, size: 20),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(label,
//                   style: const TextStyle(
//                       color: AppColors.textGrey, fontSize: 11)),
//               const SizedBox(height: 4),
//               isEditing
//                   ? TextField(
//                       controller: controller,
//                       style: const TextStyle(
//                           fontSize: 14, color: AppColors.textDark),
//                       decoration: InputDecoration(
//                         hintText: hint ?? label,
//                         isDense: true,
//                         contentPadding: EdgeInsets.zero,
//                         border: InputBorder.none,
//                       ),
//                     )
//                   : Text(
//                       controller.text.isNotEmpty
//                           ? controller.text
//                           : (hint ?? '—'),
//                       style: const TextStyle(
//                         fontSize: 14,
//                         color: AppColors.textDark,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }


















































// lib/screens/profile_screen.dart

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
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
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isEditing = false;
  bool _isLoading = false;
  bool _isUploadingPhoto = false;

  final _authService = AuthService();
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  final _picker = ImagePicker();

  late UserModel _userModel;

  @override
  void initState() {
    super.initState();

    final currentUser = _auth.currentUser!;
    _userModel = UserModel(
      uid: currentUser.uid,
      name: currentUser.displayName ?? '',
      email: currentUser.email ?? '',
      photoUrl: currentUser.photoURL ?? '',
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

  Future<void> _pickAndUploadPhoto() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
      maxWidth: 512,
    );
    if (picked == null) return;

    setState(() => _isUploadingPhoto = true);

    try {
      final ref = _storage.ref().child('profile_photos/$uid.jpg');

      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      } else {
        await ref.putFile(File(picked.path));
      }

      final downloadUrl = await ref.getDownloadURL();

      await _firestore
          .collection('users')
          .doc(uid)
          .update({'photoUrl': downloadUrl});

      await _auth.currentUser?.updatePhotoURL(downloadUrl);

      if (mounted) {
        setState(() {
          _userModel = UserModel(
            uid: _userModel.uid,
            name: _userModel.name,
            email: _userModel.email,
            phone: _userModel.phone,
            photoUrl: downloadUrl,
            role: _userModel.role,
            projectId: _userModel.projectId,
          );
        });
        _showSnack('Photo updated successfully ✅', Colors.green);
      }
    } catch (e) {
      if (mounted) _showSnack('Failed to upload photo: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  Future<void> _save() async {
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
            photoUrl: _userModel.photoUrl,
            role: _userModel.role,
            projectId: _userModel.projectId,
          );
        });
        _showSnack('Profile updated successfully ✅', Colors.green);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showSnack('Error while saving data', Colors.red);
      }
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  Widget _buildAvatar() {
    final photoUrl = _userModel.photoUrl;
    final name = _userModel.name.isNotEmpty ? _userModel.name : 'U';

    return Stack(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: AppColors.primaryLight,
          backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
          child: photoUrl.isEmpty
              ? Text(
                  name[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : null,
        ),
        if (_isEditing)
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _isUploadingPhoto ? null : _pickAndUploadPhoto,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: _isUploadingPhoto
                    ? const Padding(
                        padding: EdgeInsets.all(6),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.camera_alt,
                        color: Colors.white, size: 16),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.background,
        title: const Text(
          'Profile',
          style: TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () => setState(() => _isEditing = !_isEditing),
            child: Text(
              _isEditing ? 'Cancel' : 'Edit',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Center(child: _buildAvatar()),
            const SizedBox(height: 12),

            Text(
              _userModel.name.isNotEmpty ? _userModel.name : 'User',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
                  _ProfileField(
                    label: 'Full Name',
                    icon: Icons.person_outline,
                    controller: _nameController,
                    isEditing: _isEditing,
                  ),
                  const Divider(height: 24),
                  _ProfileField(
                    label: 'Email',
                    icon: Icons.email_outlined,
                    controller:
                        TextEditingController(text: _userModel.email),
                    isEditing: false,
                  ),
                  const Divider(height: 24),
                  _ProfileField(
                    label: 'Phone',
                    icon: Icons.phone_outlined,
                    controller: _phoneController,
                    isEditing: _isEditing,
                    hint: 'Add phone number',
                  ),
                  const Divider(height: 24),
                  _ProfileField(
                    label: 'Role',
                    icon: Icons.badge_outlined,
                    controller:
                        TextEditingController(text: _userModel.role),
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
                    Icon(Icons.logout, color: Colors.red, size: 22),
                    SizedBox(width: 12),
                    Text('Logout',
                        style: TextStyle(
                            color: Colors.red, fontWeight: FontWeight.w500)),
                    Spacer(),
                    Icon(Icons.chevron_right, color: Colors.red),
                  ],
                ),
              ),
            ),
          ],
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
  final String? hint;

  const _ProfileField({
    required this.label,
    required this.icon,
    required this.controller,
    required this.isEditing,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: AppColors.textGrey, fontSize: 11)),
              const SizedBox(height: 4),
              isEditing
                  ? TextField(
                      controller: controller,
                      style: const TextStyle(
                          fontSize: 14, color: AppColors.textDark),
                      decoration: InputDecoration(
                        hintText: hint ?? label,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                      ),
                    )
                  : Text(
                      controller.text.isNotEmpty
                          ? controller.text
                          : (hint ?? '—'),
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
            ],
          ),
        ),
      ],
    );
  }
}