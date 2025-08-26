class Habit {
  final int? id;
  final String name;
  final String description;
  final String color;
  final DateTime createdAt;
  final bool isActive;

  Habit({
    this.id,
    required this.name,
    required this.description,
    required this.color,
    required this.createdAt,
    this.isActive = true,
  });

  // Convert Habit to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'color': color,
      'created_at': createdAt.millisecondsSinceEpoch,
      'is_active': isActive ? 1 : 0,
    };
  }

  // Create Habit from Map (database result)
  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id']?.toInt(),
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      color: map['color'] ?? '#2196F3',
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      isActive: (map['is_active'] ?? 1) == 1,
    );
  }

  // Create a copy with modified fields
  Habit copyWith({
    int? id,
    String? name,
    String? description,
    String? color,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  String toString() {
    return 'Habit{id: $id, name: $name, description: $description, color: $color, createdAt: $createdAt, isActive: $isActive}';
  }
}