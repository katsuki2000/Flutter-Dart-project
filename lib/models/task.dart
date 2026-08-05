import '../exceptions/task_exceptions.dart';
import 'priority.dart';

/// Abstract base class for all task types.
/// Demonstrates explicit **abstract class** with **inheritance**:
///   Task (abstract) → StandardTask, UrgentTask
abstract class Task {
  Task({
    required this.id,
    required this.title,
    required this.priority,
    required this.createdAt,
    this.isDone = false,
  });

  /// Polymorphic factory that dispatches to the correct subtype
  /// based on the `type` field in [json].
  factory Task.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String?;
    return switch (type) {
      'urgent' => UrgentTask.fromJson(json),
      'standard' => StandardTask.fromJson(json),
      _ => throw InvalidTaskDataException(
          'Type de tâche inconnu : ${type ?? "null"}'),
    };
  }

  final String id;
  final String title;
  final Priority priority;
  final DateTime createdAt;
  bool isDone;

  /// Serializes the task to a JSON-compatible map.
  /// Must be implemented by each concrete subclass.
  Map<String, dynamic> toJson();
}

/// A standard task with no deadline constraint.
/// Concrete subclass of the abstract [Task].
class StandardTask extends Task {
  StandardTask({
    required super.id,
    required super.title,
    required super.priority,
    required super.createdAt,
    super.isDone,
  });

  /// Deserializes a [StandardTask] from a JSON map.
  factory StandardTask.fromJson(Map<String, dynamic> json) {
    return StandardTask(
      id: json['id'] as String,
      title: json['title'] as String,
      priority: Priority.values.byName(json['priority'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      isDone: json['isDone'] as bool? ?? false,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'type': 'standard',
        'id': id,
        'title': title,
        'priority': priority.name,
        'createdAt': createdAt.toIso8601String(),
        'isDone': isDone,
      };
}

/// A task with a deadline, representing an urgent/time-sensitive item.
/// Extends the abstract [Task] with an additional [deadline] field.
class UrgentTask extends Task {
  UrgentTask({
    required super.id,
    required super.title,
    required super.priority,
    required super.createdAt,
    required this.deadline,
    super.isDone,
  });

  /// Deserializes an [UrgentTask] from a JSON map.
  factory UrgentTask.fromJson(Map<String, dynamic> json) {
    return UrgentTask(
      id: json['id'] as String,
      title: json['title'] as String,
      priority: Priority.values.byName(json['priority'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      deadline: DateTime.parse(json['deadline'] as String),
      isDone: json['isDone'] as bool? ?? false,
    );
  }

  final DateTime deadline;

  @override
  Map<String, dynamic> toJson() => {
        'type': 'urgent',
        'id': id,
        'title': title,
        'priority': priority.name,
        'createdAt': createdAt.toIso8601String(),
        'deadline': deadline.toIso8601String(),
        'isDone': isDone,
      };
}
