import 'dart:io';
import 'package:args/args.dart';
import 'package:cli_task_manager/exceptions/task_exceptions.dart';
import 'package:cli_task_manager/models/priority.dart';
import 'package:cli_task_manager/models/task.dart';
import 'package:cli_task_manager/repositories/json_task_repository.dart';
import 'package:cli_task_manager/services/task_service.dart';

void main(List<String> arguments) async {
  final repo = JsonTaskRepository('tasks.json');
  final service = TaskService(repo);
  final parser = _buildParser();

  try {
    final results = parser.parse(arguments);
    final command = results.command;

    if (command == null) {
      _printUsage(parser);
      exit(1);
    }

    switch (command.name) {
      case 'add':
        await _handleAdd(command, service);
      case 'list':
        await _handleList(command, service);
      case 'done':
        await _handleDone(command, service);
      case 'delete':
        await _handleDelete(command, service);
    }
  } on TaskException catch (e) {
    print('Erreur : ${e.message}');
    exit(1);
  } on FormatException catch (e) {
    print('Erreur de format : ${e.message}');
    _printUsage(parser);
    exit(1);
  } catch (e) {
    print('Erreur inattendue : $e');
    exit(1);
  }
}

/// Builds the argument parser with all subcommands.
ArgParser _buildParser() {
  final parser = ArgParser()
    ..addCommand('add')
    ..addCommand('list')
    ..addCommand('done')
    ..addCommand('delete');

  parser.commands['add']!
    ..addOption('title', abbr: 't', mandatory: true, help: 'Titre de la tâche')
    ..addOption('priority',
        abbr: 'p',
        allowed: ['low', 'medium', 'high'],
        defaultsTo: 'medium',
        help: 'Priorité de la tâche')
    ..addOption('deadline',
        abbr: 'd', help: 'Date limite (format ISO 8601, ex: 2026-08-15)');

  parser.commands['list']!
    ..addOption('sort',
        abbr: 's',
        allowed: ['priority', 'date'],
        defaultsTo: 'date',
        help: 'Critère de tri');

  parser.commands['done']!
    ..addOption('id', abbr: 'i', mandatory: true, help: 'ID de la tâche');

  parser.commands['delete']!
    ..addOption('id', abbr: 'i', mandatory: true, help: 'ID de la tâche');

  return parser;
}

/// Prints usage information.
void _printUsage(ArgParser parser) {
  print('Usage: dart run bin/main.dart <commande> [options]');
  print('Commandes disponibles : add, list, done, delete');
  print('');
  for (final entry in parser.commands.entries) {
    print('  ${entry.key}:');
    print(entry.value.usage);
    print('');
  }
}

Future<void> _handleAdd(ArgResults command, TaskService service) async {
  final title = command['title'] as String;
  final priority = Priority.values.byName(command['priority'] as String);
  final deadlineStr = command['deadline'] as String?;
  final deadline = deadlineStr != null ? DateTime.parse(deadlineStr) : null;

  final task = await service.addTask(
    title: title,
    priority: priority,
    deadline: deadline,
  );
  print('✅ Tâche ajoutée avec succès ! (ID: ${task.id})');
}

Future<void> _handleList(ArgResults command, TaskService service) async {
  final sortOption = switch (command['sort'] as String) {
    'priority' => TaskSortOption.priority,
    _ => TaskSortOption.date,
  };
  final tasks = await service.getSortedTasks(sortBy: sortOption);

  if (tasks.isEmpty) {
    print('📋 Aucune tâche enregistrée.');
    return;
  }

  print('');
  for (final task in tasks) {
    final status = task.isDone ? '✅' : '⬜';
    final deadlineInfo = switch (task) {
      UrgentTask(:final deadline) =>
        ' │ 📅 ${deadline.toIso8601String().split("T").first}',
      StandardTask() => '',
    };
    print(
        '$status  ${task.id} │ ${task.title} (${task.priority.displayName})$deadlineInfo');
  }
  print('');
}

Future<void> _handleDone(ArgResults command, TaskService service) async {
  final id = command['id'] as String;
  await service.toggleDone(id);
  print('✅ Statut de la tâche mis à jour.');
}

Future<void> _handleDelete(ArgResults command, TaskService service) async {
  final id = command['id'] as String;
  await service.deleteTask(id);
  print('🗑️  Tâche supprimée avec succès.');
}
