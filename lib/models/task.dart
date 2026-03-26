import 'package:intl/intl.dart';

enum TaskStatus { toDo, inProgress, done }
enum TaskRecurrence { none, daily, weekly }

class Task {
  final int? id;
  final String title;
  final String description;
  final DateTime dueDate;
  final TaskStatus status;
  final int? blockedById;
  final TaskRecurrence recurrence;
  final int order;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    this.status = TaskStatus.toDo,
    this.blockedById,
    this.recurrence = TaskRecurrence.none,
    this.order = 0,
  });

  Task copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? dueDate,
    TaskStatus? status,
    int? blockedById,
    TaskRecurrence? recurrence,
    int? order,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      blockedById: blockedById ?? this.blockedById,
      recurrence: recurrence ?? this.recurrence,
      order: order ?? this.order,
    );
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      dueDate: DateTime.parse(json['due_date']),
      status: _parseStatus(json['status']),
      blockedById: json['blocked_by_id'],
      recurrence: _parseRecurrence(json['recurrence']),
      order: json['order'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'due_date': dueDate.toIso8601String(),
      'status': _statusToString(status),
      'blocked_by_id': blockedById,
      'recurrence': _recurrenceToString(recurrence),
      'order': order,
    };
  }

  static TaskStatus _parseStatus(String status) {
    switch (status) {
      case 'In Progress':
        return TaskStatus.inProgress;
      case 'Done':
        return TaskStatus.done;
      default:
        return TaskStatus.toDo;
    }
  }

  static String _statusToString(TaskStatus status) {
    switch (status) {
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.done:
        return 'Done';
      default:
        return 'To-Do';
    }
  }

  static TaskRecurrence _parseRecurrence(String? recurrence) {
    switch (recurrence) {
      case 'Daily':
        return TaskRecurrence.daily;
      case 'Weekly':
        return TaskRecurrence.weekly;
      default:
        return TaskRecurrence.none;
    }
  }

  static String _recurrenceToString(TaskRecurrence recurrence) {
    switch (recurrence) {
      case TaskRecurrence.daily:
        return 'Daily';
      case TaskRecurrence.weekly:
        return 'Weekly';
      default:
        return 'None';
    }
  }

  String get statusString {
    return _statusToString(status);
  }

  String get formatDueDate {
    return DateFormat('MMM dd, yyyy').format(dueDate);
  }
}
