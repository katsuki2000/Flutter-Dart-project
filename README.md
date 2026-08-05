# CLI Task Manager (Dart 3)

Application de gestion de tâches en ligne de commande développée en pure Dart.

## Configuration requise

- Dart SDK ^3.0.0

## Installation

```bash
dart pub get
```

## Architecture

```text
cli_task_manager/
├── bin/
│   └── main.dart                  # Point d'entrée CLI (parsing des arguments)
├── lib/
│   ├── exceptions/
│   │   └── task_exceptions.dart   # Hiérarchie d'exceptions custom
│   ├── models/
│   │   ├── priority.dart          # Enum Priority avec Comparable
│   │   └── task.dart              # Classe abstraite Task + StandardTask, UrgentTask
│   ├── repositories/
│   │   ├── repository.dart        # Interface générique Repository<T>
│   │   └── json_task_repository.dart  # Implémentation JSON de Repository<Task>
│   └── services/
│       └── task_service.dart      # Couche métier (logique applicative)
├── test/
│   └── task_manager_test.dart     # 12 tests unitaires
├── analysis_options.yaml          # Configuration du linter (strict mode)
├── .gitignore
├── README.md
└── pubspec.yaml
```

### Détail de l'architecture

Le projet suit une architecture en couches avec séparation des responsabilités :

1. **Modèles (`lib/models/`)** — Définition des données métier.
   - `Priority` : enum implémentant `Comparable<Priority>` pour le tri.
   - `Task` : **classe abstraite** définissant le contrat commun (id, title, priority, isDone, toJson).
   - `StandardTask` : tâche classique, hérite de `Task`.
   - `UrgentTask` : tâche avec deadline, hérite de `Task` en ajoutant un champ `deadline`.

2. **Repositories (`lib/repositories/`)** — Couche de persistance.
   - `Repository<T>` : **interface générique** (`abstract interface class`) définissant les opérations CRUD.
   - `JsonTaskRepository` : implémente `Repository<Task>` avec stockage en fichier JSON local.

3. **Services (`lib/services/`)** — Logique métier.
   - `TaskService` : orchestre les opérations (ajout, tri, toggle, suppression) via le repository injecté.

4. **Exceptions (`lib/exceptions/`)** — Gestion d'erreurs typée.
   - `TaskException` : classe de base pour toutes les exceptions du domaine.
   - `TaskNotFoundException`, `InvalidTaskDataException`, `StorageException` : sous-classes spécialisées.

5. **CLI (`bin/main.dart`)** — Interface utilisateur en ligne de commande avec le package `args`.

### Concepts Dart 3 utilisés

| Concept | Implémentation |
|---|---|
| **Classe abstraite + héritage** | `abstract class Task` → `StandardTask`, `UrgentTask` |
| **Interface** | `abstract interface class Repository<T>` |
| **Génériques** | `Repository<T>` implémenté comme `Repository<Task>` |
| **Exceptions custom** | `TaskException` → 3 sous-classes extensibles |
| **Enhanced enums** | `Priority` avec `Comparable`, champ `level`, getter `displayName` |
| **Switch expressions** | Désérialisation polymorphe `Task.fromJson`, tri, création de tâche |
| **Pattern matching** | Destructuration `UrgentTask(:final deadline)` dans l'affichage CLI |

## Utilisation

### Ajouter une tâche

```bash
# Tâche standard
dart run bin/main.dart add --title "Finir le rapport" --priority high

# Tâche urgente avec deadline
dart run bin/main.dart add --title "Payer factures" --priority medium --deadline 2026-08-15
```

### Lister les tâches

```bash
# Tri par priorité (haute en premier)
dart run bin/main.dart list --sort priority

# Tri par date de création (par défaut)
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

## Tests

Le projet contient **12 tests unitaires** couvrant :

- Ajout de tâches (standard et urgente)
- Validation des données (titre vide, espaces uniquement)
- Basculement du statut isDone (toggle et re-toggle)
- Suppression (existante et inexistante)
- Tri par priorité et par date
- Sérialisation/désérialisation JSON aller-retour
- Cas limites (fichier vide, ID inexistant)

```bash
dart test
```

## Analyse statique

```bash
dart analyze
```

Le fichier `analysis_options.yaml` active le mode strict (`strict-casts`, `strict-inference`, `strict-raw-types`).
