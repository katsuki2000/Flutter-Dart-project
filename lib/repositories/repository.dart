/// Generic repository interface defining CRUD operations.
/// Implementations must provide persistence for items of type [T].
abstract interface class Repository<T> {
  Future<List<T>> getAll();
  Future<T?> getById(String id);
  Future<void> save(T item);
  Future<void> update(T item);
  Future<void> delete(String id);
}
