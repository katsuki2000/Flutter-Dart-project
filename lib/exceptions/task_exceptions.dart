/// Custom exception hierarchy for task operations.
///
/// Uses standard `class` (not `sealed`/`final`) to allow extensibility
/// by consumers of this library.
class TaskException implements Exception {
  const TaskException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Thrown when a task with the given ID cannot be found.
class TaskNotFoundException extends TaskException {
  const TaskNotFoundException(String id)
      : super('Tâche introuvable (ID: $id).');
}

/// Thrown when task input data is invalid (e.g. empty title).
class InvalidTaskDataException extends TaskException {
  const InvalidTaskDataException(super.message);
}

/// Thrown when a storage read/write operation fails.
class StorageException extends TaskException {
  const StorageException(super.message);
}
