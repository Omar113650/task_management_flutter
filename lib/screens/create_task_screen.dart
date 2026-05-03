// lib/screens/create_task_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../models/task.dart';
import '../services/firestore_service.dart';
import '../widgets/custom_widgets.dart';

class CreateTaskScreen extends StatefulWidget {
  final String projectId;
  final Task? task; 
   final bool isBacklog;

  const CreateTaskScreen({
    super.key,
    required this.projectId,
    this.task,
     this.isBacklog = false, 
  });

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _assignedToController = TextEditingController();

  // Dropdown values
  String _workType = 'Feature';
  String _status = 'To Do';
  String _priority = 'Medium';

  // Dates
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 7));

  bool _isLoading = false;
  bool get _isEditing => widget.task != null;

  final _service = FirestoreService();

  @override
  void initState() {
    super.initState();
    // If editing, pre-fill form with task data
    if (_isEditing) {
      final t = widget.task!;
      _nameController.text = t.name;
      _descriptionController.text = t.description;
      _assignedToController.text = t.assignedToName;
      _workType = t.workType;
      _status = t.status;
      _priority = t.priority;
      _startDate = t.startDate;
      _endDate = t.endDate;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _assignedToController.dispose();
    super.dispose();
  }

  // Pick a date using the date picker dialog
  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final user = FirebaseAuth.instance.currentUser;

    if (_isEditing) {
      // Update existing task
      final updatedTask = widget.task!.copyWith(
        name: _nameController.text.trim(),
        workType: _workType,
        assignedToName: _assignedToController.text.trim(),
        description: _descriptionController.text.trim(),
        status: _status,
        priority: _priority,
        startDate: _startDate,
        endDate: _endDate,
      );
      final error = await _service.updateTask(updatedTask);
      setState(() => _isLoading = false);
      if (!mounted) return;
      if (error != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error)));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task updated!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } else {
      // Create new task
      final task = Task(
        id: '',
        name: _nameController.text.trim(),
        workType: _workType,
        assignedTo: user?.uid ?? '',
        assignedToName: _assignedToController.text.trim().isNotEmpty
            ? _assignedToController.text.trim()
            : (user?.displayName ?? 'Me'),
        description: _descriptionController.text.trim(),
        status: _status,
        priority: _priority,
        startDate: _startDate,
        endDate: _endDate,
        projectId: widget.projectId,
        createdBy: user?.uid ?? '',
        createdAt: DateTime.now(),
         isBacklog: widget.isBacklog,
      );

      final error = await _service.createTask(task);
      setState(() => _isLoading = false);
      if (!mounted) return;
      if (error != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error)));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task created!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          _isEditing ? 'Edit Task' : 'Create Task',
          style: const TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: LoadingOverlay(
        isLoading: _isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Task Name
                _FormField(
                  label: 'Task Name',
                  child: TextFormField(
                    controller: _nameController,
                    decoration: _inputDecoration(
                        'Task Name', Icons.task_alt_outlined),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Enter task name' : null,
                  ),
                ),

                // Work Type
                _FormField(
                  label: 'Work Type',
                  child: _DropdownField(
                    value: _workType,
                    icon: Icons.work_outline,
                    items: ['Feature', 'Bug', 'Design', 'Testing', 'DevOps'],
                    onChanged: (v) => setState(() => _workType = v!),
                  ),
                ),

                // Assigned To
                _FormField(
                  label: 'Assigned To',
                  child: TextFormField(
                    controller: _assignedToController,
                    decoration: _inputDecoration(
                        'Assigned To', Icons.person_outline),
                  ),
                ),

                // Description
                _FormField(
                  label: 'Description',
                  child: TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: _inputDecoration(
                        'Description', Icons.description_outlined),
                  ),
                ),

                // Status
                _FormField(
                  label: 'Status',
                  child: _DropdownField(
                    value: _status,
                    icon: Icons.flag_outlined,
                    items: ['To Do', 'In Progress', 'Done', 'Blocked'],
                    onChanged: (v) => setState(() => _status = v!),
                  ),
                ),

                // Priority
                _FormField(
                  label: 'Priority',
                  child: _DropdownField(
                    value: _priority,
                    icon: Icons.priority_high,
                    items: ['Low', 'Medium', 'High'],
                    onChanged: (v) => setState(() => _priority = v!),
                  ),
                ),

                // Start Date
                _FormField(
                  label: 'Start Date',
                  child: _DateField(
                    date: _startDate,
                    onTap: () => _pickDate(isStart: true),
                  ),
                ),

                // End Date
                _FormField(
                  label: 'End Date',
                  child: _DateField(
                    date: _endDate,
                    onTap: () => _pickDate(isStart: false),
                  ),
                ),

                const SizedBox(height: 24),

                CustomButton(
                  text: _isEditing ? 'Update Task' : 'Save Task',
                  onTap: _save,
                  isLoading: _isLoading,
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textGrey),
      prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.inputBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.inputBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}

// ─── HELPER WIDGETS ───────────────────────────────────────────────────────────

class _FormField extends StatelessWidget {
  final String label;
  final Widget child;

  const _FormField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String value;
  final IconData icon;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _DropdownField({
    required this.value,
    required this.icon,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
      ),
      style: const TextStyle(color: AppColors.textDark, fontSize: 14),
      items: items
          .map((item) => DropdownMenuItem(
                value: item,
                child: Text(item),
              ))
          .toList(),
    );
  }
}

class _DateField extends StatelessWidget {
  final DateTime date;
  final VoidCallback onTap;

  const _DateField({required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.inputBorder),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined,
                color: AppColors.primary, size: 20),
            const SizedBox(width: 12),
            Text(
              DateFormat('dd MMM yyyy').format(date),
              style: const TextStyle(
                  color: AppColors.textDark, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}













































