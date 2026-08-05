/// Base sealed exception class for all task-related errors.
/// Using `sealed` enables exhaustive pattern matching in catch blocks.
sealed class TaskException implements Exception {
  final String message;
  const TaskException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

/// Thrown when a task with the given ID cannot be found.
final class TaskNotFoundException extends TaskException {
  const TaskNotFoundException(String id)
      : super('Tâche introuvable (ID: $id).');
}

/// Thrown when task input data is invalid (e.g. empty title).
final class InvalidTaskDataException extends TaskException {
  const InvalidTaskDataException(super.message);
}

/// Thrown when a storage read/write operation fails.
final class StorageException extends TaskException {
  const StorageException(super.message);
}
