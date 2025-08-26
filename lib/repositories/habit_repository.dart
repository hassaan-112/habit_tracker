import 'package:sqflite/sqflite.dart';
import '../models/habit_model.dart';
import '../models/habit_entry_model.dart';
import 'database_helper.dart';

class HabitRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  // Habit CRUD operations
  Future<int> insertHabit(Habit habit) async {
    final db = await _databaseHelper.database;
    return await db.insert('habits', habit.toMap());
  }

  Future<List<Habit>> getAllHabits() async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'habits',
      where: 'is_active = ?',
      whereArgs: [1],
      orderBy: 'created_at DESC',
    );

    return List.generate(maps.length, (i) => Habit.fromMap(maps[i]));
  }

  Future<Habit?> getHabitById(int id) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'habits',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Habit.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateHabit(Habit habit) async {
    final db = await _databaseHelper.database;
    return await db.update(
      'habits',
      habit.toMap(),
      where: 'id = ?',
      whereArgs: [habit.id],
    );
  }

  Future<int> deleteHabit(int id) async {
    final db = await _databaseHelper.database;
    // Soft delete by setting is_active to false
    return await db.update(
      'habits',
      {'is_active': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> hardDeleteHabit(int id) async {
    final db = await _databaseHelper.database;
    // First delete all habit entries
    await db.delete(
      'habit_entries',
      where: 'habit_id = ?',
      whereArgs: [id],
    );
    // Then delete the habit
    return await db.delete(
      'habits',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Habit Entry CRUD operations
  Future<int> insertHabitEntry(HabitEntry entry) async {
    final db = await _databaseHelper.database;
    return await db.insert(
      'habit_entries',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<HabitEntry>> getHabitEntriesForDate(DateTime date) async {
    final db = await _databaseHelper.database;
    final dateString = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    final List<Map<String, dynamic>> maps = await db.query(
      'habit_entries',
      where: 'date = ?',
      whereArgs: [dateString],
    );

    return List.generate(maps.length, (i) => HabitEntry.fromMap(maps[i]));
  }

  Future<HabitEntry?> getHabitEntry(int habitId, DateTime date) async {
    final db = await _databaseHelper.database;
    final dateString = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    final List<Map<String, dynamic>> maps = await db.query(
      'habit_entries',
      where: 'habit_id = ? AND date = ?',
      whereArgs: [habitId, dateString],
    );

    if (maps.isNotEmpty) {
      return HabitEntry.fromMap(maps.first);
    }
    return null;
  }

  Future<List<HabitEntry>> getHabitEntriesForHabit(int habitId, {int? limit}) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'habit_entries',
      where: 'habit_id = ?',
      whereArgs: [habitId],
      orderBy: 'date DESC',
      limit: limit,
    );

    return List.generate(maps.length, (i) => HabitEntry.fromMap(maps[i]));
  }

  Future<int> updateHabitEntry(HabitEntry entry) async {
    final db = await _databaseHelper.database;
    return await db.update(
      'habit_entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  Future<int> deleteHabitEntry(int id) async {
    final db = await _databaseHelper.database;
    return await db.delete(
      'habit_entries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> toggleHabitCompletion(int habitId, DateTime date) async {
    final existingEntry = await getHabitEntry(habitId, date);

    if (existingEntry != null) {
      // Update existing entry
      final updatedEntry = existingEntry.copyWith(
        isCompleted: !existingEntry.isCompleted,
      );
      return await updateHabitEntry(updatedEntry);
    } else {
      // Create new entry
      final newEntry = HabitEntry(
        habitId: habitId,
        date: date,
        isCompleted: true,
      );
      return await insertHabitEntry(newEntry);
    }
  }

  // Statistics and analytics
  Future<int> getHabitStreak(int habitId) async {
    final db = await _databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT date FROM habit_entries 
      WHERE habit_id = ? AND is_completed = 1 
      ORDER BY date DESC
    ''', [habitId]);

    if (maps.isEmpty) return 0;

    int streak = 0;
    DateTime currentDate = DateTime.now();

    for (var map in maps) {
      final entryDate = DateTime.parse(map['date']);
      final daysDiff = currentDate.difference(entryDate).inDays;

      if (daysDiff == streak) {
        streak++;
        currentDate = entryDate;
      } else {
        break;
      }
    }

    return streak;
  }

  Future<double> getHabitCompletionRate(int habitId, {int days = 30}) async {
    final db = await _databaseHelper.database;
    final endDate = DateTime.now();
    final startDate = endDate.subtract(Duration(days: days));

    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT COUNT(*) as completed FROM habit_entries 
      WHERE habit_id = ? AND date >= ? AND date <= ? AND is_completed = 1
    ''', [
      habitId,
      '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}',
      '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}'
    ]);

    final completed = maps.first['completed'] as int;
    return completed / days;
  }
}