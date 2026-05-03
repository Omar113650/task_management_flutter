// lib/screens/my_tasks_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../constants/app_colors.dart';
import '../models/task.dart';
import '../services/firestore_service.dart';
import '../widgets/custom_widgets.dart';
import 'task_details_screen.dart';
class MyTasksScreen extends StatelessWidget {
  const MyTasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final service = FirestoreService();

    return Column(
      children: [
        // AppBar بديل (عشان انت شلت Scaffold)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
          color: AppColors.background,
          child: const Text(
            'My Tasks',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        Expanded(
          child: StreamBuilder<List<Task>>(
            stream: service.getUserTasks(user?.uid ?? ''),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              // 🔥 مهم جدًا: fallback آمن
              final tasks = snapshot.data ?? [];

              if (tasks.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.task_outlined,
                          size: 64, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      const Text(
                        'No tasks assigned to you',
                        style: TextStyle(color: AppColors.textGrey),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: tasks.length,
                itemBuilder: (context, i) {
                  final task = tasks[i];
                  return TaskCard(
                    title: task.name,
                    assignee: task.assignedToName,
                    status: task.status,
                    priority: task.priority,
                    workType: task.workType,
                    endDate: task.endDate,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TaskDetailsScreen(task: task),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}