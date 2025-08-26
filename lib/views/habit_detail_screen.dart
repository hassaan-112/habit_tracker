import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../viewmodels/habit_view_model.dart';
import '../models/habit_model.dart';
import 'add_habit_screen.dart';

class HabitDetailsScreen extends StatefulWidget {
  final Habit habit;

  const HabitDetailsScreen({super.key, required this.habit});

  @override
  State<HabitDetailsScreen> createState() => _HabitDetailsScreenState();
}

class _HabitDetailsScreenState extends State<HabitDetailsScreen> {
  Map<String, dynamic>? _stats;
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  void _loadStats() async {
    final viewModel = context.read<HabitViewModel>();
    final stats = await viewModel.getHabitStats(widget.habit.id!);
    setState(() {
      _stats = stats;
      _isLoadingStats = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.habit.name),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Theme.of(context).primaryColor, Theme.of(context).primaryColor.withOpacity(0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _navigateToEdit,
            icon: const Icon(Icons.edit),
          ).animate().fadeIn(duration: 300.ms, delay: 200.ms),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Habit Info Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Color(int.parse(widget.habit.color.replaceFirst('#', '0xFF'))),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.habit.name,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              if (widget.habit.description.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    widget.habit.description,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 8),
                        Text(
                          'Created: ${_formatDate(widget.habit.createdAt)}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),

            const SizedBox(height: 24),

            // Statistics Section
            Text(
              'Statistics',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 100.ms),

            const SizedBox(height: 16),

            if (_isLoadingStats)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                  )),
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 200.ms)
            else
              Row(
                children: [
                  // Current Streak
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.local_fire_department,
                      title: 'Current Streak',
                      value: '${_stats?['streak'] ?? 0}',
                      subtitle: 'days',
                      color: Colors.orange,
                    ).animate().fadeIn(duration: 400.ms, delay: 200.ms).scale(curve: Curves.easeInOut),
                  ),

                  const SizedBox(width: 16),

                  // Completion Rate
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.bar_chart,
                      title: 'Success Rate',
                      value: '${_stats?['completionRate'] ?? 0}%',
                      subtitle: 'last 30 days',
                      color: Colors.green,
                    ).animate().fadeIn(duration: 400.ms, delay: 300.ms).scale(curve: Curves.easeInOut),
                  ),
                ],
              ),

            const SizedBox(height: 24),

            // Quick Actions Section
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ).animate().fadeIn(duration: 400.ms, delay: 400.ms),

            const SizedBox(height: 16),

            Consumer<HabitViewModel>(
              builder: (context, viewModel, child) {
                final isCompletedToday = viewModel.isHabitCompleted(
                  widget.habit.id!,
                  DateTime.now(),
                );

                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Toggle Today's Completion
                        ListTile(
                          leading: Icon(
                            isCompletedToday ? Icons.check_circle : Icons.radio_button_unchecked,
                            color: isCompletedToday ? Colors.green : Colors.grey,
                          ),
                          title: const Text('Mark as completed today'),
                          subtitle: Text(
                            isCompletedToday
                                ? 'Great job! You completed this habit today.'
                                : 'Tap to mark this habit as completed for today.',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          onTap: () {
                            viewModel.toggleHabitCompletion(
                              widget.habit.id!,
                              DateTime.now(),
                            );
                          },
                        ).animate().fadeIn(duration: 400.ms, delay: 500.ms).scale(curve: Curves.easeInOut),

                        const Divider(),

                        // Edit Habit
                        ListTile(
                          leading: const Icon(Icons.edit, color: Colors.blue),
                          title: const Text('Edit habit'),
                          subtitle: Text(
                            'Modify name, description, or color',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          onTap: _navigateToEdit,
                        ).animate().fadeIn(duration: 400.ms, delay: 600.ms).scale(curve: Curves.easeInOut),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [Colors.white, color.withOpacity(0.1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  void _navigateToEdit() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddHabitScreen(habit: widget.habit),
      ),
    ).then((_) {
      // Refresh stats when returning from edit
      _loadStats();
    });
  }
}
