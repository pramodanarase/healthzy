import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../services/dashboard_service.dart';
import '../../logging/screens/food_log_screen.dart';
import '../../logging/screens/exercise_log_screen.dart';
import '../../chat/screens/chat_screen.dart';

/// Main dashboard screen
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _dashboardService = DashboardService();
  int _adherenceScore = 0;
  List<TaskItem> _todayTasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    try {
      final data = await _dashboardService.getTodayData();
      setState(() {
        _adherenceScore = data['adherenceScore'] as int;
        _todayTasks = data['tasks'] as List<TaskItem>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Healthzy'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChatScreen()),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Adherence Score Card
                    _buildAdherenceCard(),
                    const SizedBox(height: 24),
                    // Today's Tasks
                    Text(
                      "Today's Tasks",
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    ..._todayTasks.map((task) => _buildTaskCard(task)),
                    const SizedBox(height: 16),
                    // Quick Actions
                    _buildQuickActions(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildAdherenceCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              'Adherence Score',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 120,
              height: 120,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: _adherenceScore / 100,
                    strokeWidth: 12,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _adherenceScore >= 80
                          ? AppTheme.successColor
                          : _adherenceScore >= 50
                              ? AppTheme.warningColor
                              : AppTheme.errorColor,
                    ),
                  ),
                  Text(
                    '$_adherenceScore%',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _adherenceScore >= 80
                  ? 'Great job! Keep it up! 🎉'
                  : _adherenceScore >= 50
                      ? 'You\'re doing well! 💪'
                      : 'Let\'s get back on track! 💚',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(TaskItem task) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: task.completed
              ? AppTheme.successColor
              : AppTheme.textSecondary,
          child: Icon(
            task.completed ? Icons.check : Icons.radio_button_unchecked,
            color: Colors.white,
          ),
        ),
        title: Text(task.title),
        subtitle: task.subtitle != null ? Text(task.subtitle!) : null,
        trailing: task.completed
            ? const Icon(Icons.check_circle, color: AppTheme.successColor)
            : IconButton(
                icon: const Icon(Icons.arrow_forward_ios, size: 16),
                onPressed: () => _handleTaskAction(task),
              ),
        onTap: task.completed ? null : () => _handleTaskAction(task),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildActionButton(
                  icon: Icons.restaurant,
                  label: 'Log Meal',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FoodLogScreen()),
                    ).then((_) => _loadDashboardData());
                  },
                ),
                _buildActionButton(
                  icon: Icons.fitness_center,
                  label: 'Log Exercise',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ExerciseLogScreen()),
                    ).then((_) => _loadDashboardData());
                  },
                ),
                _buildActionButton(
                  icon: Icons.chat,
                  label: 'Chat',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ChatScreen()),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
            child: Icon(icon, color: AppTheme.primaryColor),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  void _handleTaskAction(TaskItem task) {
    switch (task.type) {
      case TaskType.meal:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FoodLogScreen()),
        ).then((_) => _loadDashboardData());
        break;
      case TaskType.exercise:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ExerciseLogScreen()),
        ).then((_) => _loadDashboardData());
        break;
      case TaskType.steps:
        // Steps are auto-synced
        break;
    }
  }
}

/// Task item model
class TaskItem {
  final String title;
  final String? subtitle;
  final bool completed;
  final TaskType type;

  TaskItem({
    required this.title,
    this.subtitle,
    required this.completed,
    required this.type,
  });
}

enum TaskType { meal, exercise, steps }

