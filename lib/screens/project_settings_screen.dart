// // lib/screens/project_settings_screen.dart

// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import '../constants/app_colors.dart';
// import '../services/firestore_service.dart';
// import '../widgets/custom_widgets.dart';

// class ProjectSettingsScreen extends StatefulWidget {
//   final String projectId;
//   const ProjectSettingsScreen({super.key, required this.projectId});

//   @override
//   State<ProjectSettingsScreen> createState() => _ProjectSettingsScreenState();
// }

// class _ProjectSettingsScreenState extends State<ProjectSettingsScreen> {
//   final _nameController = TextEditingController();
//   final _descriptionController = TextEditingController();
//   bool _isLoading = false;
//   bool _isFetching = true;
//   String? _errorMessage;

//   final _service = FirestoreService();
//   final _user = FirebaseAuth.instance.currentUser;

//   @override
//   void initState() {
//     super.initState();
//     _loadProject();
//   }

//   Future<void> _loadProject() async {
//     final data = await _service.getProject(widget.projectId);
//     setState(() {
//       _isFetching = false;
//       if (data != null) {
//         _nameController.text = data['name'] ?? '';
//         _descriptionController.text = data['description'] ?? '';
//       }
//     });
//   }

//   Future<void> _save() async {
//     setState(() => _isLoading = true);
//     final error = await _service.updateProject(
//       widget.projectId,
//       _nameController.text.trim(),
//       _descriptionController.text.trim(),
//     );
//     setState(() => _isLoading = false);
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(error ?? 'Project updated!'),
//         backgroundColor: error != null ? Colors.red : Colors.green,
//       ),
//     );
//     if (error == null) Navigator.pop(context);
//   }

//   Future<void> _createProject() async {
//     setState(() => _isLoading = true);
//     final id = await _service.createProject(
//       name: _nameController.text.trim(),
//       description: _descriptionController.text.trim(),
//       adminId: _user?.uid ?? '',
//     );
//     setState(() => _isLoading = false);
//     if (!mounted) return;
//     if (id != null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Project created! Share the project ID with your team.'),
//           backgroundColor: Colors.green,
//         ),
//       );
//       Navigator.pop(context);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final hasProject = widget.projectId.isNotEmpty &&
//         widget.projectId != (_user?.uid ?? 'default');

//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F5F5),
//       appBar: AppBar(
//         backgroundColor: AppColors.background,
//         iconTheme: const IconThemeData(color: Colors.white),
//         title: const Text('Project Settings',
//             style: TextStyle(
//                 color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
//         elevation: 0,
//       ),
//       body: _isFetching
//           ? const Center(
//               child: CircularProgressIndicator(color: AppColors.primary))
//           : SingleChildScrollView(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Header card
//                   Container(
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: AppColors.primary,
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     child: Row(
//                       children: [
//                         Container(
//                           width: 50,
//                           height: 50,
//                           decoration: BoxDecoration(
//                             color: Colors.white.withOpacity(0.2),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: const Icon(Icons.folder_outlined,
//                               color: Colors.white, size: 28),
//                         ),
//                         const SizedBox(width: 14),
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Text('Project',
//                                 style: TextStyle(
//                                     color: Colors.white70, fontSize: 12)),
//                             Text(
//                               _nameController.text.isNotEmpty
//                                   ? _nameController.text
//                                   : 'No project yet',
//                               style: const TextStyle(
//                                   color: Colors.white,
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.bold),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),

//                   const SizedBox(height: 24),

//                   const Text('Project Name',
//                       style: TextStyle(
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.textDark)),
//                   const SizedBox(height: 8),
//                   TextField(
//                     controller: _nameController,
//                     decoration: InputDecoration(
//                       hintText: 'Enter project name',
//                       filled: true,
//                       fillColor: Colors.white,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide:
//                             const BorderSide(color: AppColors.inputBorder),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide:
//                             const BorderSide(color: AppColors.inputBorder),
//                       ),
//                     ),
//                   ),

//                   const SizedBox(height: 16),

//                   const Text('Description',
//                       style: TextStyle(
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.textDark)),
//                   const SizedBox(height: 8),
//                   TextField(
//                     controller: _descriptionController,
//                     maxLines: 4,
//                     decoration: InputDecoration(
//                       hintText: 'Describe the project...',
//                       filled: true,
//                       fillColor: Colors.white,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide:
//                             const BorderSide(color: AppColors.inputBorder),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide:
//                             const BorderSide(color: AppColors.inputBorder),
//                       ),
//                     ),
//                   ),

//                   const SizedBox(height: 28),

//                   CustomButton(
//                     text: hasProject ? 'Save Changes' : 'Create Project',
//                     onTap: hasProject ? _save : _createProject,
//                     isLoading: _isLoading,
//                   ),

//                   if (hasProject) ...[
//                     const SizedBox(height: 30),
//                     const Divider(),
//                     const SizedBox(height: 16),
//                     const Text('Danger Zone',
//                         style: TextStyle(
//                             color: Colors.red, fontWeight: FontWeight.bold)),
//                     const SizedBox(height: 12),
//                     CustomButton(
//                       text: 'Delete Project',
//                       onTap: () {
//                         // TODO: implement delete project
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(
//                               content: Text('Delete project coming soon')),
//                         );
//                       },
//                       color: Colors.red.shade50,
//                       textColor: Colors.red,
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//     );
//   }
// }









































/// lib/screens/project_settings_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../constants/app_colors.dart';
import '../services/firestore_service.dart';
import '../widgets/custom_widgets.dart';

class ProjectSettingsScreen extends StatefulWidget {
  final String projectId;
  const ProjectSettingsScreen({super.key, required this.projectId});

  @override
  State<ProjectSettingsScreen> createState() => _ProjectSettingsScreenState();
}

class _ProjectSettingsScreenState extends State<ProjectSettingsScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isLoading = false;
  bool _isFetching = true;

  final _service = FirestoreService();
  final _user = FirebaseAuth.instance.currentUser;

  late bool _hasProject;

  @override
  void initState() {
    super.initState();
    _hasProject = widget.projectId.isNotEmpty &&
        widget.projectId != (_user?.uid ?? 'default');
    _loadProject();
  }

  Future<void> _loadProject() async {
    if (_hasProject) {
      final data = await _service.getProject(widget.projectId);
      if (mounted) {
        setState(() {
          _isFetching = false;
          if (data != null) {
            _nameController.text = data['name'] ?? '';
            _descriptionController.text = data['description'] ?? '';
          }
        });
      }
    } else {
      if (mounted) setState(() => _isFetching = false);
    }
  }

  // ─── Validation ────────────────────────────────────────────
  bool _validate() {
    if (_nameController.text.trim().isEmpty) {
      _showSnack('Please enter project name', Colors.red);
      return false;
    }
    return true;
  }

  // ─── Update Project ─────────────────────────────────────────
  Future<void> _save() async {
    if (!_validate()) return;

    setState(() => _isLoading = true);
    final error = await _service.updateProject(
      widget.projectId,
      _nameController.text.trim(),
      _descriptionController.text.trim(),
    );
    setState(() => _isLoading = false);

    if (!mounted) return;
    if (error == null) {
      _showSnack('Project updated successfully ✅', Colors.green);
      Navigator.pop(context);
    } else {
      _showSnack('Failed to update project. Try again.', Colors.red);
    }
  }

  // ─── Create Project ─────────────────────────────────────────
  Future<void> _createProject() async {
    if (!_validate()) return;

    setState(() => _isLoading = true);
    final id = await _service.createProject(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      adminId: _user?.uid ?? '',
    );
    setState(() => _isLoading = false);

    if (!mounted) return;
    if (id != null) {
      _showSnack('Project created successfully ✅', Colors.green);
      Navigator.pop(context, id);
    } else {
      _showSnack(
          'Failed to create project. Check your internet connection.',
          Colors.red);
    }
  }

  // ─── Delete Project ─────────────────────────────────────────
  Future<void> _deleteProject() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Project'),
        content: const Text(
            'Are you sure? This will permanently delete the project and all its tasks.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    final error = await _service.deleteProject(widget.projectId);
    setState(() => _isLoading = false);

    if (!mounted) return;
    if (error == null) {
      _showSnack('Project deleted successfully', Colors.green);
      Navigator.pop(context, 'deleted');
    } else {
      _showSnack('Failed to delete project', Colors.red);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          _hasProject ? 'Project Settings' : 'New Project',
          style: const TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: _isFetching
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.folder_outlined,
                              color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _hasProject
                                    ? 'Your Current Project'
                                    : 'Create Project',
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 12),
                              ),
                              Text(
                                _nameController.text.isNotEmpty
                                    ? _nameController.text
                                    : 'No project yet',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Project Name
                  const Text('Project Name',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Enter project name',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: AppColors.inputBorder),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Description
                  const Text('Description',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _descriptionController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Write project description...',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: AppColors.inputBorder),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  CustomButton(
                    text: _hasProject
                        ? 'Save Changes'
                        : 'Create Project',
                    onTap: _hasProject ? _save : _createProject,
                    isLoading: _isLoading,
                  ),

                  if (_hasProject) ...[
                    const SizedBox(height: 30),
                    const Divider(),
                    const SizedBox(height: 16),
                    const Text('Danger Zone',
                        style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Text(
                      'Deleting this project will permanently remove all related tasks.',
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      text: 'Delete Project',
                      onTap: _deleteProject,
                      color: Colors.red.shade50,
                      textColor: Colors.red,
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}