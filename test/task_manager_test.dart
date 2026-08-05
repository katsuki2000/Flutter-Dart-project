import 'dart:io';
import 'package:cli_task_manager/exceptions/task_exceptions.dart';
import 'package:cli_task_manager/models/priority.dart';
import 'package:cli_task_manager/models/task.dart';
import 'package:cli_task_manager/repositories/json_task_repository.dart';
import 'package:cli_task_manager/services/task_service.dart';
import 'package:test/test.dart';

void main() {
  late Directory tempDir;
  late File testFile;
  late JsonTaskRepository repository;
  late TaskService service;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('cli_task_manager_test_');
    testFile = File('${tempDir.path}/test_tasks.json');
    repository = JsonTaskRepository(testFile.path);
    service = TaskService(repository);
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  // ──────────────────────────────────────────
  // StandardTask CRUD
  // ──────────────────────────────────────────

  test('Ajout d\'une tâche standard', () async {
    final task = await service.addTask(
      title: 'Tester Dart',
      priority: Priority.high,
    );
    expect(task.title, equals('Tester Dart'));
    expect(task.priority, equals(Priority.high));
    expect(task.isDone, isFalse);
    expect(task, isA<StandardTask>());

    final allTasks = await repository.getAll();
    expect(allTasks.length, equals(1));
  });

  test('Levée d\'exception sur titre vide', () {
    expect(
      () async => await service.addTask(title: '', priority: Priority.low),
      throwsA(isA<InvalidTaskDataException>()),
    );
  });

  test('Levée d\'exception sur titre avec espaces uniquement', () {
    expect(
      () async => await service.addTask(title: '   ', priority: Priority.low),
      throwsA(isA<InvalidTaskDataException>()),
    );
  });

  test('Basculement de l\'état (isDone)', () async {
    final task = await service.addTask(
      title: 'Tâche à faire',
      priority: Priority.medium,
    );
    await service.toggleDone(task.id);

    final updatedTask = await repository.getById(task.id);
    expect(updatedTask?.isDone, isTrue);

    // Toggle back
    await service.toggleDone(task.id);
    final revertedTask = await repository.getById(task.id);
    expect(revertedTask?.isDone, isFalse);
  });

  test('Suppression d\'une tâche existante', () async {
    final task = await service.addTask(
      title: 'Tâche temporaire',
      priority: Priority.low,
    );
    await service.deleteTask(task.id);

    final allTasks = await repository.getAll();
    expect(allTasks, isEmpty);
  });

  test('Levée d\'exception lors de la suppression d\'une tâche inexistante',
      () {
    expect(
      () async => await service.deleteTask('invalid_id'),
      throwsA(isA<TaskNotFoundException>()),
    );
  });

  // ──────────────────────────────────────────
  // UrgentTask
  // ──────────────────────────────────────────

  test('Ajout d\'une tâche urgente avec deadline', () async {
    final deadline = DateTime(2026, 12, 31);
    final task = await service.addTask(
      title: 'Livrer le projet',
      priority: Priority.high,
      deadline: deadline,
    );

    expect(task, isA<UrgentTask>());
    final urgent = task as UrgentTask;
    expect(urgent.deadline, equals(deadline));
    expect(urgent.title, equals('Livrer le projet'));

    final allTasks = await repository.getAll();
    expect(allTasks.length, equals(1));
    expect(allTasks.first, isA<UrgentTask>());
  });

  // ──────────────────────────────────────────
  // Sorting
  // ──────────────────────────────────────────

  test('Tri des tâches par priorité (haute en premier)', () async {
    await service.addTask(title: 'Basse', priority: Priority.low);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await service.addTask(title: 'Haute', priority: Priority.high);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await service.addTask(title: 'Moyenne', priority: Priority.medium);

    final tasks = await service.getSortedTasks(
      sortBy: TaskSortOption.priority,
    );

    expect(tasks[0].title, equals('Haute'));
    expect(tasks[1].title, equals('Moyenne'));
    expect(tasks[2].title, equals('Basse'));
  });

  test('Tri des tâches par date de création', () async {
    await service.addTask(title: 'Première', priority: Priority.low);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await service.addTask(title: 'Deuxième', priority: Priority.high);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await service.addTask(title: 'Troisième', priority: Priority.medium);

    final tasks = await service.getSortedTasks(sortBy: TaskSortOption.date);

    expect(tasks[0].title, equals('Première'));
    expect(tasks[1].title, equals('Deuxième'));
    expect(tasks[2].title, equals('Troisième'));
  });

  // ──────────────────────────────────────────
  // JSON Serialization / Deserialization
  // ──────────────────────────────────────────

  test('Sérialisation/Désérialisation JSON aller-retour', () async {
    final deadline = DateTime(2026, 9, 15);
    await service.addTask(title: 'Standard', priority: Priority.low);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await service.addTask(
      title: 'Urgente',
      priority: Priority.high,
      deadline: deadline,
    );

    // Read back from file through a fresh repository instance
    final freshRepo = JsonTaskRepository(testFile.path);
    final tasks = await freshRepo.getAll();

    expect(tasks.length, equals(2));
    expect(tasks[0], isA<StandardTask>());
    expect(tasks[1], isA<UrgentTask>());
    expect((tasks[1] as UrgentTask).deadline, equals(deadline));
  });

  // ──────────────────────────────────────────
  // Edge cases
  // ──────────────────────────────────────────

  test('Lecture depuis un fichier JSON vide', () async {
    await testFile.create();
    await testFile.writeAsString('');

    final tasks = await repository.getAll();
    expect(tasks, isEmpty);
  });

  test('ToggleDone sur un ID inexistant lève TaskNotFoundException', () {
    expect(
      () async => await service.toggleDone('nonexistent'),
      throwsA(isA<TaskNotFoundException>()),
    );
  });
}
