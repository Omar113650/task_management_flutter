import 'package:cloud_firestore/cloud_firestore.dart';

class Task {
  final String id;
  final String name;
  final String workType;     
  final String assignedTo;   
  final String assignedToName;
  final String description;
  final String status;      
  final String priority;   
  final DateTime startDate;
  final DateTime endDate;
  final String projectId;
  final String createdBy;
  final DateTime createdAt;
  final List<String> attachments; 
  final bool isBacklog;

// all is required
  Task({
    required this.id,
    required this.name,
    required this.workType,
    required this.assignedTo,
    required this.assignedToName,
    required this.description,
    required this.status,
    required this.priority,
    required this.startDate,
    required this.endDate,
    required this.projectId,
    required this.createdBy,
    required this.createdAt,
    this.attachments = const [],
    this.isBacklog = false,
  });


  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'workType': workType,
      'assignedTo': assignedTo,
      'assignedToName': assignedToName,
      'description': description,
      'status': status,
      'priority': priority,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'projectId': projectId,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'attachments': attachments,
      'isBacklog': isBacklog,
    };
  }

factory Task.fromMap(Map<String, dynamic> map) {
  DateTime parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  return Task(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    workType: map['workType'] ?? 'Feature',
    assignedTo: map['assignedTo'] ?? '',
    assignedToName: map['assignedToName'] ?? '',
    description: map['description'] ?? '',
    status: map['status'] ?? 'To Do',
    priority: map['priority'] ?? 'Medium',
    startDate: parseDate(map['startDate']),
    endDate: parseDate(map['endDate']),    
    projectId: map['projectId'] ?? '',
    createdBy: map['createdBy'] ?? '',
    createdAt: parseDate(map['createdAt']),
    attachments: List<String>.from(map['attachments'] ?? []),
    isBacklog: map['isBacklog'] ?? false,
  );

}

  Task copyWith({
    String? name,
    String? workType,
    String? assignedTo,
    String? assignedToName,
    String? description,
    String? status,
    String? priority,
    DateTime? startDate,
    DateTime? endDate,
    bool? isBacklog,
  }) {
    return Task(
      id: id,
      name: name ?? this.name,
      workType: workType ?? this.workType,
      assignedTo: assignedTo ?? this.assignedTo,
      assignedToName: assignedToName ?? this.assignedToName,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      projectId: projectId,
      createdBy: createdBy,
      createdAt: createdAt,
      attachments: attachments,
      isBacklog: isBacklog ?? this.isBacklog,
    );
  }
}
