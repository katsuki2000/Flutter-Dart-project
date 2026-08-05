import '../exceptions/task_exceptions.dart';
import '../models/priority.dart';
import '../models/task.dart';
import '../repositories/repository.dart';

/// Sorting options for task listing.
enum TaskSortOption { priority, date }

/// Business service layer that orchestrates task operations
/// through the injected [Repository].
class TaskService {
  final Repository<Task> _repository;

  TaskService(this._repository);

  /// Creates and persists a new task.
  /// Creates an [UrgentTask] if [deadline] is provided, otherwise a [StandardTask].
  Future<Task> addTask({
    required String title,
    required Priority priority,
    DateTime? deadline,
  }) async {
    if (title.trim().isEmpty) {
      throw const InvalidTaskDataException('Le titre ne peut pas être vide.');
    }

    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final now = DateTime.now();

    final Task task = switch (deadline) {
      final d? => UrgentTask(
          id: id,
          title: title,
          priority: priority,
          createdAt: now,
          deadline: d,
        ),
      null => StandardTask(
          id: id,
          title: title,
          priority: priority,
          createdAt: now,
        ),
    };

    await _repository.save(task);
    return task;
  }

  /// Returns all tasks sorted according to [sortBy].
  Future<List<Task>> getSortedTasks({
    TaskSortOption sortBy = TaskSortOption.date,
  }) async {
    final tasks = await _repository.getAll();
    switch (sortBy) {
      case TaskSortOption.priority:
        tasks.sort((a, b) => b.priority.compareTo(a.priority));
      case TaskSortOption.date:
        tasks.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }
    return tasks;
  }

  /// Toggles the completion status of the task with the given [id].
  Future<void> toggleDone(String id) async {
    final task = await _repository.getById(id);
    if (task == null) throw TaskNotFoundException(id);
    task.isDone = !task.isDone;
    await _repository.update(task);
  }

  /// Deletes the task with the given [id].
  Future<void> deleteTask(String id) async {
    await _repository.delete(id);
  }
}
