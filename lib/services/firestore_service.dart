import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _uuid = const Uuid();



  Future<String?> createTask(Task task) async {
    try {
      final id = _uuid.v4();
      final newTask = Task(
        id: id,
        name: task.name,
        workType: task.workType,
        assignedTo: task.assignedTo,
        assignedToName: task.assignedToName,
        description: task.description,
        status: task.status,
        priority: task.priority,
        startDate: task.startDate,
        endDate: task.endDate,
   
        projectId: task.projectId,
        createdBy: task.createdBy,
        createdAt: DateTime.now(),
        isBacklog: task.isBacklog,
      );
      await _db.collection('tasks').doc(id).set(newTask.toMap());
      return null;
    } catch (e) {
      return 'Failed to create task: $e';
    }
  }

  Future<String?> updateTask(Task task) async {
    try {
      await _db.collection('tasks').doc(task.id).update(task.toMap());
      return null;
    } catch (e) {
      return 'Failed to update task: $e';
    }
  }

  Future<String?> deleteTask(String taskId) async {
    try {
      await _db.collection('tasks').doc(taskId).delete();
      return null;
    } catch (e) {
      return 'Failed to delete task: $e';
    }
  }

  Stream<List<Task>> getProjectTasks(String projectId) {
    return _db
        .collection('tasks')
        .where('projectId', isEqualTo: projectId)
        .where('isBacklog', isEqualTo: false)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Task.fromMap(doc.data())).toList());
  }

  Stream<List<Task>> getUserTasks(String userId) {
    return _db
        .collection('tasks')
        .where('assignedTo', isEqualTo: userId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Task.fromMap(doc.data())).toList());
  }

  Stream<List<Task>> getBacklogTasks(String projectId) {
    return _db
        .collection('tasks')
        .where('projectId', isEqualTo: projectId)
        .where('isBacklog', isEqualTo: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Task.fromMap(doc.data())).toList());
  }

  Future<List<Task>> searchTasks(String query, String projectId) async {
    try {
      final snapshot = await _db
          .collection('tasks')
          .where('projectId', isEqualTo: projectId)
          .get();
      return snapshot.docs
          .map((doc) => Task.fromMap(doc.data()))
          .where((task) =>
              task.name.toLowerCase().contains(query.toLowerCase()) ||
              task.description.toLowerCase().contains(query.toLowerCase()))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> updateTaskStatus(
    String taskId,
    String status, {
    required String taskName,
    required String projectId,
    required String userId,
  }) async {
    await _db.collection('tasks').doc(taskId).update({'status': status});
    await _createNotification(
      userId: userId,
      projectId: projectId,
      title: _statusNotifTitle(status),
      body: '"$taskName" was moved to $status',
      type: 'status_update',
    );
  }



  Future<String?> submitTask({
    required String taskId,
    required String projectId,
    required String userId,
    required String userName,
    required String content,
  }) async {
    try {
      final id = _uuid.v4();
      await _db.collection('submissions').doc(id).set({
        'id': id,
        'taskId': taskId,
        'projectId': projectId,
        'userId': userId,
        'userName': userName,
        'content': content,
        'submittedAt': Timestamp.fromDate(DateTime.now()),
      });
      return null;
    } catch (e) {
      return 'Failed to submit: $e';
    }
  }

  Stream<List<Map<String, dynamic>>> getTaskSubmissions(String taskId) {
    return _db
        .collection('submissions')
        .where('taskId', isEqualTo: taskId)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map((d) => d.data()).toList();
      list.sort((a, b) {
        final aT = (a['submittedAt'] as Timestamp?)?.toDate() ?? DateTime(0);
        final bT = (b['submittedAt'] as Timestamp?)?.toDate() ?? DateTime(0);
        return bT.compareTo(aT);
      });
      return list;
    });
  }



  Future<void> _createNotification({
    required String userId,
    required String projectId,
    required String title,
    required String body,
    required String type,
  }) async {
    try {
      final id = _uuid.v4();
      await _db.collection('notifications').doc(id).set({
        'id': id,
        'userId': userId,
        'projectId': projectId,
        'title': title,
        'body': body,
        'type': type,
        'read': false,
        'createdAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (_) {}
  }

  String _statusNotifTitle(String status) {
    switch (status) {
      case 'Done':
        return 'Task Completed ✅';
      case 'In Progress':
        return 'Task In Progress 🔄';
      case 'Blocked':
        return 'Task Blocked ⛔';
      default:
        return 'Task Updated';
    }
  }

  Stream<List<Map<String, dynamic>>> getNotifications(String userId) {
    return _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map((doc) => doc.data()).toList();
      list.sort((a, b) {
        final aTime =
            (a['createdAt'] as Timestamp?)?.toDate() ?? DateTime(0);
        final bTime =
            (b['createdAt'] as Timestamp?)?.toDate() ?? DateTime(0);
        return bTime.compareTo(aTime);
      });
      return list.take(20).toList();
    });
  }

  Future<void> markAllNotificationsRead(String userId) async {
    final snapshot = await _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('read', isEqualTo: false)
        .get();
    for (var doc in snapshot.docs) {
      await doc.reference.update({'read': true});
    }
  }

  Future<void> markNotificationRead(String notifId) async {
    if (notifId.isEmpty) return;
    await _db
        .collection('notifications')
        .doc(notifId)
        .update({'read': true});
  }



  Stream<List<UserModel>> getTeamMembers(String projectId) {
    return _db
        .collection('users')
        .where('projectId', isEqualTo: projectId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => UserModel.fromMap(doc.data()))
            .toList());
  }

  Future<String?> addUserToProject(String userId, String projectId) async {
    try {
      await _db
          .collection('users')
          .doc(userId)
          .update({'projectId': projectId});
      return null;
    } catch (e) {
      return 'Failed to add user: $e';
    }
  }

  Future<UserModel?> getUserByEmail(String email) async {
    try {
      final snapshot = await _db
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      if (snapshot.docs.isNotEmpty) {
        return UserModel.fromMap(snapshot.docs.first.data());
      }
      return null;
    } catch (e) {
      return null;
    }
  }



  Future<String?> createProject({
    required String name,
    required String description,
    required String adminId,
  }) async {
    try {
      final id = _uuid.v4();
      await _db.collection('projects').doc(id).set({
        'id': id,
        'name': name,
        'description': description,
        'adminId': adminId,
        'memberIds': [adminId],
        'createdAt': DateTime.now().toIso8601String(),
      });
      await _db.collection('users').doc(adminId).update({'projectId': id});
      return id;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getProject(String projectId) async {
    try {
      final doc = await _db.collection('projects').doc(projectId).get();
      return doc.data();
    } catch (e) {
      return null;
    }
  }

  Future<String?> updateProject(
    String projectId,
    String name,
    String description,
  ) async {
    try {
      await _db.collection('projects').doc(projectId).update({
        'name': name,
        'description': description,
      });
      return null;
    } catch (e) {
      return 'Failed to update project.';
    }
  }

  Future<String?> deleteProject(String projectId) async {
    try {
      final tasks = await _db
          .collection('tasks')
          .where('projectId', isEqualTo: projectId)
          .get();
      for (var doc in tasks.docs) {
        await doc.reference.delete();
      }
      await _db.collection('projects').doc(projectId).delete();
      return null;
    } catch (e) {
      return 'Failed to delete project: $e';
    }
  }

  Future<String?> updateUserPhoto(String uid, String photoUrl) async {
    try {
      await _db.collection('users').doc(uid).update({'photoUrl': photoUrl});
      return null;
    } catch (e) {
      return 'Failed to update photo.';
    }
  }


Stream<List<UserModel>> getProjectUsers(String projectId) {
  return _db
      .collection('users')
      .where('projectId', isEqualTo: projectId)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .toList());
}

}



