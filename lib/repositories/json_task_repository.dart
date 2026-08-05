import 'dart:convert';
import 'dart:io';

import '../exceptions/task_exceptions.dart';
import '../models/task.dart';
import 'repository.dart';

/// JSON file-backed implementation of [Repository] for [Task] objects.
/// Delegates deserialization to [Task.fromJson] polymorphic factory.
class JsonTaskRepository implements Repository<Task> {
  final File _file;

  JsonTaskRepository(String filePath) : _file = File(filePath);

  @override
  Future<List<Task>> getAll() async {
    try {
      if (!await _file.exists()) return [];
      final content = await _file.readAsString();
      if (content.trim().isEmpty) return [];

      final List<dynamic> jsonList = jsonDecode(content) as List<dynamic>;
      return jsonList
          .map((json) => Task.fromJson(json as Map<String, dynamic>))
          .toList();
    } on TaskException {
      rethrow;
    } catch (e) {
      throw StorageException('Erreur de lecture du fichier JSON : $e');
    }
  }

  @override
  Future<Task?> getById(String id) async {
    final tasks = await getAll();
    return tasks.where((task) => task.id == id).firstOrNull;
  }

  @override
  Future<void> save(Task item) async {
    final tasks = await getAll();
    tasks.add(item);
    await _saveAll(tasks);
  }

  @override
  Future<void> update(Task item) async {
    final tasks = await getAll();
    final index = tasks.indexWhere((t) => t.id == item.id);
    if (index == -1) throw TaskNotFoundException(item.id);
    tasks[index] = item;
    await _saveAll(tasks);
  }

  @override
  Future<void> delete(String id) async {
    final tasks = await getAll();
    final initialLength = tasks.length;
    tasks.removeWhere((t) => t.id == id);
    if (tasks.length == initialLength) throw TaskNotFoundException(id);
    await _saveAll(tasks);
  }

  Future<void> _saveAll(List<Task> tasks) async {
    try {
      final jsonString = jsonEncode(tasks.map((t) => t.toJson()).toList());
      await _file.writeAsString(jsonString);
    } catch (e) {
      throw StorageException('Erreur d\'écriture dans le fichier JSON : $e');
    }
  }
}
