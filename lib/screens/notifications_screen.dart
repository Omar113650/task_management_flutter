// lib/screens/notifications_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../constants/app_colors.dart';
import '../services/firestore_service.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final service = FirestoreService();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Notifications',
            style: TextStyle(color: Colors.white, fontSize: 18)),
        actions: [
          TextButton(
            onPressed: () => service.markAllNotificationsRead(user?.uid ?? ''),
            child: const Text('Mark all read',
                style: TextStyle(color: Colors.white70, fontSize: 12)),
          ),
        ],
        elevation: 0,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: service.getNotifications(user?.uid ?? ''),
        builder: (context, snapshot) {
          final notifications = snapshot.data ?? [];

          // Show sample notifications if empty (for demo)
          if (notifications.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _NotifCard(
                  icon: Icons.task_alt,
                  color: AppColors.statusDone,
                  title: 'Task Completed',
                  subtitle: 'A task was marked as done.',
                  time: '2 hours ago',
                  isRead: false,
                ),
                _NotifCard(
                  icon: Icons.person_add_outlined,
                  color: AppColors.primary,
                  title: 'New Member Added',
                  subtitle: 'A new team member joined your project.',
                  time: 'Yesterday',
                  isRead: true,
                ),
                _NotifCard(
                  icon: Icons.assignment_late_outlined,
                  color: AppColors.priorityHigh,
                  title: 'Task Overdue',
                  subtitle: 'A task has passed its deadline.',
                  time: '3 days ago',
                  isRead: true,
                ),
              ],
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: notifications.length,
            itemBuilder: (ctx, i) {
              final n = notifications[i];
              return _NotifCard(
                icon: Icons.notifications_outlined,
                color: AppColors.primary,
                title: n['title'] ?? 'Notification',
                subtitle: n['body'] ?? '',
                time: '',
                isRead: n['read'] ?? false,
              );
            },
          );
        },
      ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String time;
  final bool isRead;

  const _NotifCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.isRead,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isRead ? Colors.white : AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isRead ? Colors.transparent : AppColors.primary.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                        fontSize: 14)),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: const TextStyle(
                        color: AppColors.textGrey, fontSize: 12)),
              ],
            ),
          ),
          Column(
            children: [
              Text(time,
                  style: const TextStyle(
                      color: AppColors.textGrey, fontSize: 11)),
              if (!isRead) ...[
                const SizedBox(height: 6),
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

