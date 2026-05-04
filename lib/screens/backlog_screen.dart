import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/task.dart';
import '../services/firestore_service.dart';
import '../widgets/custom_widgets.dart';
import 'task_details_screen.dart';
import 'create_task_screen.dart';

class BacklogScreen extends StatelessWidget {
  final String projectId;

  const BacklogScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Tasks Board',
          style: TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CreateTaskScreen(projectId: projectId),
          ),
        ),
      ),

      body: StreamBuilder<List<Task>>(
        stream: service.getProjectTasks(projectId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final tasks = snapshot.data ?? [];

          final todo =
              tasks.where((t) => t.status == "To Do").toList();

          final inProgress =
              tasks.where((t) => t.status == "In Progress").toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSection("To Do", todo),
              const SizedBox(height: 16),
              _buildSection("In Progress", inProgress),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSection(String title, List<Task> tasks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "$title (${tasks.length})",
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 10),

        if (tasks.isEmpty)
          const Text(
            "No tasks",
            style: TextStyle(color: AppColors.textGrey),
          )
        else
          Column(
            children: tasks.map((task) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Builder(
                  builder: (context) {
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
                          builder: (_) =>
                              TaskDetailsScreen(task: task),
                        ),
                      ),
                    );
                  },
                ),
              );
            }).toList(),
          ),
      ],
    );
  }
}