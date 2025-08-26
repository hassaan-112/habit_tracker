import 'package:flutter/foundation.dart';
import '../models/habit_model.dart';
import '../models/habit_entry_model.dart';
import '../repositories/habit_repository.dart';

class HabitViewModel extends ChangeNotifier {
  final HabitRepository _repository = HabitRepository();

  List<Habit> _habits = [];
  List<HabitEntry> _todayEntries = [];
  bool _isLoading = false;
  String? _error;
  DateTime _selectedDate = DateTime.now();

  // Getters
  List<Habit> get habits => _habits;
  List<HabitEntry> get todayEntries => _todayEntries;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime get selectedDate => _selectedDate;

  // Set selected date
  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
    loadHabitEntriesForDate(date);
  }

  // Load all habits
  Future<void> loadHabits() async {
    _setLoading(true);
    try {
      _habits = await _repository.getAllHabits();
      _error = null;
    } catch (e) {
      _error = 'Failed to load habits: $e';
      debugPrint('Error loading habits: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Load habit entries for a specific date
  Future<void> loadHabitEntriesForDate(DateTime date) async {
    try {
      _todayEntries = await _repository.getHabitEntriesForDate(date);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load entries: $e';
      debugPrint('Error loading entries: $e');
      notifyListeners();
    }
  }

  // Add a new habit
  Future<bool> addHabit(String name, String description, String color) async {
    if (name.trim().isEmpty) {
      _error = 'Habit name cannot be empty';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    try {
      final habit = Habit(
        name: name.trim(),
        description: description.trim(),
        color: color,
        createdAt: DateTime.now(),
      );

      await _repository.insertHabit(habit);
      await loadHabits(); // Refresh the list
      _error = null;
      return true;
    } catch (e) {
      _error = 'Failed to add habit: $e';
      debugPrint('Error adding habit: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update an existing habit
  Future<bool> updateHabit(Habit habit) async {
    if (habit.name.trim().isEmpty) {
      _error = 'Habit name cannot be empty';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    try {
      await _repository.updateHabit(habit);
      await loadHabits(); // Refresh the list
      _error = null;
      return true;
    } catch (e) {
      _error = 'Failed to update habit: $e';
      debugPrint('Error updating habit: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Delete a habit
  Future<bool> deleteHabit(int habitId) async {
    _setLoading(true);
    try {
      await _repository.deleteHabit(habitId);
      await loadHabits(); // Refresh the list
      await loadHabitEntriesForDate(_selectedDate); // Refresh entries
      _error = null;
      return true;
    } catch (e) {
      _error = 'Failed to delete habit: $e';
      debugPrint('Error deleting habit: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Toggle habit completion for a specific date
  Future<bool> toggleHabitCompletion(int habitId, DateTime date) async {
    try {
      await _repository.toggleHabitCompletion(habitId, date);
      await loadHabitEntriesForDate(date);
      _error = null;
      return true;
    } catch (e) {
      _error = 'Failed to toggle habit: $e';
      debugPrint('Error toggling habit: $e');
      notifyListeners();
      return false;
    }
  }

  // Check if a habit is completed on a specific date
  bool isHabitCompleted(int habitId, DateTime date) {
    final entry = _todayEntries.firstWhere(
          (entry) => entry.habitId == habitId && isSameDate(entry.date, date),
      orElse: () => HabitEntry(
        habitId: habitId,
        date: date,
        isCompleted: false,
      ),
    );
    return entry.isCompleted;
  }

  // Get habit statistics
  Future<Map<String, dynamic>> getHabitStats(int habitId) async {
    try {
      final streak = await _repository.getHabitStreak(habitId);
      final completionRate = await _repository.getHabitCompletionRate(habitId);

      return {
        'streak': streak,
        'completionRate': (completionRate * 100).round(),
      };
    } catch (e) {
      debugPrint('Error getting habit stats: $e');
      return {
        'streak': 0,
        'completionRate': 0,
      };
    }
  }

  // Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Helper function to compare dates
  bool isSameDate(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  // Initialize data
  Future<void> initialize() async {
    await loadHabits();
    await loadHabitEntriesForDate(_selectedDate);
  }
}