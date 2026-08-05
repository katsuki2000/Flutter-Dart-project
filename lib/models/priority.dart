/// Task priority levels, implementing [Comparable] for sorting.
enum Priority implements Comparable<Priority> {
  low(1),
  medium(2),
  high(3);

  const Priority(this.level);

  final int level;

  /// Display-friendly name in uppercase (e.g. "HIGH").
  String get displayName => name.toUpperCase();

  @override
  int compareTo(Priority other) => level.compareTo(other.level);
}
