// // lib/screens/task_details_screen.dart

// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../constants/app_colors.dart';
// import '../models/task.dart';
// import '../services/firestore_service.dart';
// import 'create_task_screen.dart';

// class TaskDetailsScreen extends StatefulWidget {
//   final Task task;

//   const TaskDetailsScreen({super.key, required this.task});

//   @override
//   State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
// }

// class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
//   late Task _task;
//   final _service = FirestoreService();

//   @override
//   void initState() {
//     super.initState();
//     _task = widget.task;
//   }

//   Color get _statusColor {
//     switch (_task.status) {
//       case 'In Progress':
//         return AppColors.statusInProgress;
//       case 'Done':
//         return AppColors.statusDone;
//       case 'Blocked':
//         return AppColors.statusBlocked;
//       default:
//         return AppColors.statusTodo;
//     }
//   }

//   Color get _priorityColor {
//     switch (_task.priority) {
//       case 'High':
//         return AppColors.priorityHigh;
//       case 'Low':
//         return AppColors.priorityLow;
//       default:
//         return AppColors.priorityMedium;
//     }
//   }

//   Color _getStatusColor(String status) {
//     switch (status) {
//       case 'In Progress':
//         return AppColors.statusInProgress;
//       case 'Done':
//         return AppColors.statusDone;
//       case 'Blocked':
//         return AppColors.statusBlocked;
//       default:
//         return AppColors.statusTodo;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F5F5),
//       appBar: AppBar(
//         backgroundColor: AppColors.background,
//         iconTheme: const IconThemeData(color: Colors.white),
//         title: const Text(
//           'Task Details',
//           style: TextStyle(color: Colors.white, fontSize: 18),
//         ),
//         actions: [
//           // Edit button
//           IconButton(
//             icon: const Icon(Icons.edit_outlined, color: Colors.white),
//             onPressed: () async {
//               await Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) =>
//                       CreateTaskScreen(projectId: _task.projectId, task: _task),
//                 ),
//               );
//             },
//           ),
//           // Delete button
//           IconButton(
//             icon: const Icon(Icons.delete_outline, color: Colors.red),
//             onPressed: () async {
//               final confirm = await showDialog<bool>(
//                 context: context,
//                 builder: (ctx) => AlertDialog(
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   title: const Text('Delete Task'),
//                   content: const Text(
//                     'Are you sure you want to delete this task?',
//                   ),
//                   actions: [
//                     TextButton(
//                       onPressed: () => Navigator.pop(ctx, false),
//                       child: const Text('Cancel'),
//                     ),
//                     TextButton(
//                       onPressed: () => Navigator.pop(ctx, true),
//                       child: const Text(
//                         'Delete',
//                         style: TextStyle(color: Colors.red),
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//               if (confirm == true) {
//                 await _service.deleteTask(_task.id);
//                 if (!context.mounted) return;
//                 Navigator.pop(context);
//               }
//             },
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ─── Title card ───────────────────────────────────────
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       _Badge(label: _task.status, color: _statusColor),
//                       const SizedBox(width: 8),
//                       _Badge(label: _task.priority, color: _priorityColor),
//                       const SizedBox(width: 8),
//                       _Badge(label: _task.workType, color: AppColors.primary),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   Text(
//                     _task.name,
//                     style: const TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                       color: AppColors.textDark,
//                     ),
//                   ),
//                   const SizedBox(height: 6),
//                   Text(
//                     'Created ${DateFormat('dd MMM yyyy').format(_task.createdAt)}',
//                     style: const TextStyle(
//                       color: AppColors.textGrey,
//                       fontSize: 12,
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 12),

//             // ─── Status changer ───────────────────────────────────
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'Update Status',
//                     style: TextStyle(
//                       fontWeight: FontWeight.bold,
//                       color: AppColors.textDark,
//                     ),
//                   ),
//                   const SizedBox(height: 12),
//                   SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     child: Row(
//                       children: ['To Do', 'In Progress', 'Done', 'Blocked'].map(
//                         (s) {
//                           final isSelected = s == _task.status;
//                           final c = _getStatusColor(s);
//                           return GestureDetector(
//                             onTap: () async {
//                               // await _service.updateTaskStatus(_task.id, s);

//                               // await service.updateTaskStatus(
//                               //   _task.id,
//                               //   s,
//                               //   taskName: _task.name,
//                               //   projectId: _task.projectId,
//                               //   userId: _task.assignedTo,
//                               // );
//                               // ✅ بيحدث الـ UI فوراً من غير ما ينتظر Firestore
//                               setState(() {
//                                 _task = _task.copyWith(status: s);
//                               });
//                               if (!context.mounted) return;
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(
//                                   content: Text('Status updated to $s'),
//                                   backgroundColor: Colors.green,
//                                 ),
//                               );
//                             },
//                             child: AnimatedContainer(
//                               duration: const Duration(milliseconds: 200),
//                               curve: Curves.easeInOut,
//                               margin: const EdgeInsets.only(right: 8),
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 14,
//                                 vertical: 8,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: isSelected ? c : c.withOpacity(0.1),
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                               child: Text(
//                                 s,
//                                 style: TextStyle(
//                                   color: isSelected ? Colors.white : c,
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                             ),
//                           );
//                         },
//                       ).toList(),
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 12),

//             // ─── Details card ─────────────────────────────────────
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'Details',
//                     style: TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 16,
//                       color: AppColors.textDark,
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   _DetailRow(
//                     icon: Icons.person_outline,
//                     label: 'Assigned To',
//                     value: _task.assignedToName.isNotEmpty
//                         ? _task.assignedToName
//                         : 'Unassigned',
//                   ),
//                   _DetailRow(
//                     icon: Icons.calendar_today_outlined,
//                     label: 'Start Date',
//                     value: DateFormat('dd MMM yyyy').format(_task.startDate),
//                   ),
//                   _DetailRow(
//                     icon: Icons.event_outlined,
//                     label: 'Due Date',
//                     value: DateFormat('dd MMM yyyy').format(_task.endDate),
//                   ),
//                   _DetailRow(
//                     icon: Icons.work_outline,
//                     label: 'Work Type',
//                     value: _task.workType,
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 12),

//             // ─── Description card ─────────────────────────────────
//             if (_task.description.isNotEmpty)
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Description',
//                       style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 16,
//                         color: AppColors.textDark,
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     Text(
//                       _task.description,
//                       style: const TextStyle(
//                         color: AppColors.textGrey,
//                         fontSize: 14,
//                         height: 1.6,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//             const SizedBox(height: 30),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ─── HELPER WIDGETS ───────────────────────────────────────────────────────────

// class _Badge extends StatelessWidget {
//   final String label;
//   final Color color;

//   const _Badge({required this.label, required this.color});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(6),
//         border: Border.all(color: color.withOpacity(0.3)),
//       ),
//       child: Text(
//         label,
//         style: TextStyle(
//           color: color,
//           fontSize: 12,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     );
//   }
// }

// class _DetailRow extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final String value;

//   const _DetailRow({
//     required this.icon,
//     required this.label,
//     required this.value,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 14),
//       child: Row(
//         children: [
//           Icon(icon, color: AppColors.primary, size: 18),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: const TextStyle(
//                     color: AppColors.textGrey,
//                     fontSize: 11,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   value,
//                   style: const TextStyle(
//                     color: AppColors.textDark,
//                     fontSize: 14,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }








































// lib/screens/task_details_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_colors.dart';
import '../models/task.dart';
import '../services/firestore_service.dart';
import 'create_task_screen.dart';

class TaskDetailsScreen extends StatefulWidget {
  final Task task;

  const TaskDetailsScreen({super.key, required this.task});

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late Task _task;
  final _service = FirestoreService();

  @override
  void initState() {
    super.initState();
    _task = widget.task;
  }

  Color get _statusColor => _getStatusColor(_task.status);

  Color get _priorityColor {
    switch (_task.priority) {
      case 'High': return AppColors.priorityHigh;
      case 'Low': return AppColors.priorityLow;
      default: return AppColors.priorityMedium;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'In Progress': return AppColors.statusInProgress;
      case 'Done': return AppColors.statusDone;
      case 'Blocked': return AppColors.statusBlocked;
      default: return AppColors.statusTodo;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Task Details',
            style: TextStyle(color: Colors.white, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.white),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CreateTaskScreen(
                    projectId: _task.projectId,
                    task: _task,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  title: const Text('Delete Task'),
                  content: const Text(
                      'Are you sure you want to delete this task?'),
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
              if (confirm == true) {
                await _service.deleteTask(_task.id);
                if (!context.mounted) return;
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Title card ───────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _Badge(label: _task.status, color: _statusColor),
                      const SizedBox(width: 8),
                      _Badge(label: _task.priority, color: _priorityColor),
                      const SizedBox(width: 8),
                      _Badge(label: _task.workType, color: AppColors.primary),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(_task.name,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark)),
                  const SizedBox(height: 6),
                  Text(
                    'Created ${DateFormat('dd MMM yyyy').format(_task.createdAt)}',
                    style: const TextStyle(
                        color: AppColors.textGrey, fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ─── Status changer ───────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Update Status',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark)),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['To Do', 'In Progress', 'Done', 'Blocked']
                          .map((s) {
                        final isSelected = s == _task.status;
                        final c = _getStatusColor(s);
                        return GestureDetector(
                          onTap: () async {
                            // ✅ بيحدث Firestore + يكتب notification + يحدث Dashboard
                            await _service.updateTaskStatus(
                              _task.id,
                              s,
                              taskName: _task.name,
                              projectId: _task.projectId,
                              userId: _task.assignedTo,
                            );
                            setState(() => _task = _task.copyWith(status: s));
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Status updated to $s'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeInOut,
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? c : c.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              s,
                              style: TextStyle(
                                color: isSelected ? Colors.white : c,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ─── Details card ─────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Details',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppColors.textDark)),
                  const SizedBox(height: 16),
                  _DetailRow(
                    icon: Icons.person_outline,
                    label: 'Assigned To',
                    value: _task.assignedToName.isNotEmpty
                        ? _task.assignedToName
                        : 'Unassigned',
                  ),
                  _DetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Start Date',
                    value: DateFormat('dd MMM yyyy').format(_task.startDate),
                  ),
                  _DetailRow(
                    icon: Icons.event_outlined,
                    label: 'Due Date',
                    value: DateFormat('dd MMM yyyy').format(_task.endDate),
                  ),
                  _DetailRow(
                    icon: Icons.work_outline,
                    label: 'Work Type',
                    value: _task.workType,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ─── Description ──────────────────────────────────
            if (_task.description.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Description',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppColors.textDark)),
                    const SizedBox(height: 12),
                    Text(
                      _task.description,
                      style: const TextStyle(
                          color: AppColors.textGrey,
                          fontSize: 14,
                          height: 1.6),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: AppColors.textGrey, fontSize: 11)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}






