class HabitEntry {
  final int? id;
  final int habitId;
  final DateTime date;
  final bool isCompleted;
  final String? notes;

  HabitEntry({
    this.id,
    required this.habitId,
    required this.date,
    required this.isCompleted,
    this.notes,
  });

  // Convert HabitEntry to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'habit_id': habitId,
      'date': _dateToString(date),
      'is_completed': isCompleted ? 1 : 0,
      'notes': notes,
    };
  }

  // Create HabitEntry from Map (database result)
  factory HabitEntry.fromMap(Map<String, dynamic> map) {
    return HabitEntry(
      id: map['id']?.toInt(),
      habitId: map['habit_id']?.toInt() ?? 0,
      date: _stringToDate(map['date']),
      isCompleted: (map['is_completed'] ?? 0) == 1,
      notes: map['notes'],
    );
  }

  // Helper method to convert DateTime to string (YYYY-MM-DD format)
  static String _dateToString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Helper method to convert string to DateTime
  static DateTime _stringToDate(String dateString) {
    final parts = dateString.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  // Create a copy with modified fields
  HabitEntry copyWith({
    int? id,
    int? habitId,
    DateTime? date,
    bool? isCompleted,
    String? notes,
  }) {
    return HabitEntry(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      date: date ?? this.date,
      isCompleted: isCompleted ?? this.isCompleted,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() {
    return 'HabitEntry{id: $id, habitId: $habitId, date: $date, isCompleted: $isCompleted, notes: $notes}';
  }
}