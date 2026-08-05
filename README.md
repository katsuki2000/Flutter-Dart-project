# CLI Task Manager (Dart 3)

Application de gestion de tâches en ligne de commande développée en pure Dart.

## Architecture

```text
cli_task_manager/
├── bin/
│   └── main.dart              # Point d'entrée CLI
├── lib/
│   ├── exceptions/
│   │   └── task_exceptions.dart   # Exceptions custom (sealed)
│   ├── models/
│   │   ├── priority.dart          # Enum avec Comparable
│   │   └── task.dart              # Hiérarchie sealed : Task → StandardTask, UrgentTask
│   ├── repositories/
│   │   ├── repository.dart        # Interface générique Repository<T>
│   │   └── json_task_repository.dart  # Implémentation JSON
│   └── services/
│       └── task_service.dart      # Couche métier
├── test/
│   └── task_manager_test.dart     # 12 tests unitaires
├── README.md
└── pubspec.yaml
```

## Fonctionnalités Dart 3 utilisées

- **`sealed class`** : `Task` (exhaustive pattern matching) et `TaskException`
- **`final class`** : `StandardTask`, `UrgentTask`, sous-classes d'exceptions
- **`abstract interface class`** : `Repository<T>` (générique)
- **Switch expressions** : Désérialisation polymorphe, création de tâches, tri
- **Pattern matching destructuré** : `UrgentTask(:final deadline)` dans l'affichage CLI
- **`firstOrNull`** : Recherche dans le repository sans try/catch

## Configuration requise

- Dart SDK ^3.0.0

## Installation

```bash
dart pub get
```

## Utilisation

### Ajouter une tâche

```bash
dart run bin/main.dart add --title "Finir le rapport" --priority high
dart run bin/main.dart add --title "Payer factures" --priority medium --deadline 2026-08-15
```

### Lister les tâches

```bash
dart run bin/main.dart list --sort priority
dart run bin/main.dart list --sort date
```

### Marquer comme terminée

```bash
dart run bin/main.dart done --id <ID_DE_LA_TACHE>
```

### Supprimer une tâche

```bash
dart run bin/main.dart delete --id <ID_DE_LA_TACHE>
```

## Exécuter les tests

```bash
dart test
```
