import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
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

  String _workType = 'Feature';
  String _status = 'To Do';
  String _priority = 'Medium';

  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 7));

  bool _isLoading = false;
  bool _userError = false; // ← خطأ الـ user picker
  bool _dateError = false; // ← خطأ التواريخ
  bool get _isEditing => widget.task != null;

  final _service = FirestoreService();

  List<Map<String, dynamic>> _users = [];

  String? _selectedUserId;
  String? _selectedUserName;

  @override
  void initState() {
    super.initState();
    _loadUsers();

    if (_isEditing) {
      final t = widget.task!;
      _nameController.text = t.name;
      _descriptionController.text = t.description;

      _selectedUserId = t.assignedTo;
      _selectedUserName = t.assignedToName;

      _workType = t.workType;
      _status = t.status;
      _priority = t.priority;
      _startDate = t.startDate;
      _endDate = t.endDate;
    }
  }

  Future<void> _loadUsers() async {
    final snap = await FirebaseFirestore.instance.collection('users').get();
    setState(() {
      _users = snap.docs.map((e) {
        return {'uid': e.id, 'name': e['name'], 'email': e['email']};
      }).toList();
    });
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;

          if (_startDate.isBefore(_endDate)) _dateError = false;
        } else {
          _endDate = picked;
          if (_endDate.isAfter(_startDate)) _dateError = false;
        }
      });
    }
  }

  bool _validateAll() {
    bool formValid = _formKey.currentState!.validate();

    setState(() {
      _userError = _selectedUserId == null;
      _dateError = !_endDate.isAfter(_startDate);
    });

    return formValid && !_userError && !_dateError;
  }

  Future<void> _save() async {
    if (!_validateAll()) return;

    setState(() => _isLoading = true);

    final user = FirebaseAuth.instance.currentUser;

    if (_isEditing) {
      final updatedTask = widget.task!.copyWith(
        name: _nameController.text.trim(),
        workType: _workType,
        assignedTo: _selectedUserId!,
        assignedToName: _selectedUserName ?? '',
        description: _descriptionController.text.trim(),
        status: _status,
        priority: _priority,
        startDate: _startDate,
        endDate: _endDate,
      );
      await _service.updateTask(updatedTask);
    } else {
      final task = Task(
        id: '',
        name: _nameController.text.trim(),
        workType: _workType,
        assignedTo: _selectedUserId!,
        assignedToName: _selectedUserName ?? '',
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
      await _service.createTask(task);
    }

    setState(() => _isLoading = false);

    if (!mounted) return;
    Navigator.pop(context);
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
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: LoadingOverlay(
        isLoading: _isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
            
                _field(
                  label: "Task Name",
                  child: TextFormField(
                    controller: _nameController,
                    decoration: _inputDecoration("Task Name", Icons.task_alt),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Task name is required';
                      }
                      if (v.trim().length < 3) {
                        return 'Task name must be at least 3 characters';
                      }
                      if (v.trim().length > 100) {
                        return 'Task name must be less than 100 characters';
                      }
                      return null;
                    },
                  ),
                ),

           
                _field(
                  label: "Work Type",
                  child: _dropdown(
                    value: _workType,
                    items: const [
                      'Feature',
                      'Bug',
                      'Design',
                      'Testing',
                      'DevOps',
                    ],
                    onChanged: (v) => setState(() => _workType = v!),
                  ),
                ),

             
                _field(
                  label: "Assign To",
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _userPicker(),
                      if (_userError)
                        const Padding(
                          padding: EdgeInsets.only(top: 6, left: 12),
                          child: Text(
                            'Please select a user to assign this task',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),

            
                _field(
                  label: "Description",
                  child: TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: _inputDecoration(
                      "Description",
                      Icons.description,
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Description is required';
                      }
                      if (v.trim().length < 10) {
                        return 'Description must be at least 10 characters';
                      }
                      return null;
                    },
                  ),
                ),

             
                _field(
                  label: "Status",
                  child: _dropdown(
                    value: _status,
                    items: const ['To Do', 'In Progress', 'Done', 'Blocked'],
                    onChanged: (v) => setState(() => _status = v!),
                  ),
                ),

                _field(
                  label: "Priority",
                  child: _dropdown(
                    value: _priority,
                    items: const ['Low', 'Medium', 'High'],
                    onChanged: (v) => setState(() => _priority = v!),
                  ),
                ),

                _field(
                  label: "Start Date",
                  child: _date(_startDate, () => _pickDate(isStart: true)),
                ),

      
                _field(
                  label: "End Date",
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _date(
                        _endDate,
                        () => _pickDate(isStart: false),
                        hasError: _dateError,
                      ),
                      if (_dateError)
                        const Padding(
                          padding: EdgeInsets.only(top: 6, left: 12),
                          child: Text(
                            'End date must be after start date',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                CustomButton(
                  text: _isEditing ? "Update Task" : "Create Task",
                  onTap: _save,
                  isLoading: _isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _userPicker() {
    return GestureDetector(
      onTap: _openUserSheet,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: _box(hasError: _userError),
        child: Row(
          children: [
            Icon(
              Icons.person_outline,
              color: _userError ? Colors.red : AppColors.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _selectedUserName ?? "Select User",
                style: TextStyle(
                  color: _userError ? Colors.red : AppColors.textDark,
                ),
              ),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }

  void _openUserSheet() {
    TextEditingController search = TextEditingController();
    List<Map<String, dynamic>> filtered = List.from(_users);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModal) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: search,
                    decoration: _inputDecoration("Search user", Icons.search),
                    onChanged: (v) {
                      setModal(() {
                        filtered = _users
                            .where(
                              (u) =>
                                  u['name'].toString().toLowerCase().contains(
                                    v.toLowerCase(),
                                  ) ||
                                  u['email'].toString().toLowerCase().contains(
                                    v.toLowerCase(),
                                  ),
                            )
                            .toList();
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (_, i) {
                        final u = filtered[i];
                        return ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.person),
                          ),
                          title: Text(u['name']),
                          subtitle: Text(u['email']),
                          onTap: () {
                            setState(() {
                              _selectedUserId = u['uid'];
                              _selectedUserName = u['name'];
                              _userError = false; // ← امسح الخطأ عند الاختيار
                            });
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _field({required String label, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _date(DateTime date, VoidCallback onTap, {bool hasError = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: _box(hasError: hasError),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today,
              color: hasError ? Colors.red : AppColors.primary,
            ),
            const SizedBox(width: 10),
            Text(
              DateFormat('dd MMM yyyy').format(date),
              style: TextStyle(
                color: hasError ? Colors.red : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdown({
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: _box(),
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        underline: const SizedBox(),
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.primary),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
    );
  }

  BoxDecoration _box({bool hasError = false}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: hasError ? Colors.red : Colors.grey.shade300,
        width: hasError ? 1.5 : 1,
      ),
    );
  }
}
