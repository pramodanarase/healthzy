import '../../../core/database/database_helper.dart';
import '../../../core/models/daily_log_model.dart';
import '../../../core/models/plan_model.dart';
import '../../auth/services/auth_service.dart';
import '../screens/dashboard_screen.dart' show TaskItem, TaskType;
import 'dart:math';

/// Dashboard service - provides today's data
class DashboardService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final AuthService _authService = AuthService();

  /// Get today's dashboard data
  Future<Map<String, dynamic>> getTodayData() async {
    final user = await _authService.getCurrentUser();
    if (user == null) {
      return {'adherenceScore': 0, 'tasks': <TaskItem>[]};
    }

    final today = DateTime.now();
    final todayStr = today.toIso8601String().split('T')[0];

    // Get today's log
    final db = await _dbHelper.database;
    final logMaps = await db.query(
      'daily_logs',
      where: 'user_id = ? AND date = ?',
      whereArgs: [user.userId, todayStr],
      limit: 1,
    );

    DailyLogModel? todayLog;
    if (logMaps.isNotEmpty) {
      todayLog = DailyLogModel.fromMap(logMaps.first);
    } else {
      // Create new log for today
      final logId = 'log_${DateTime.now().millisecondsSinceEpoch}';
      todayLog = DailyLogModel(
        logId: logId,
        userId: user.userId,
        date: today,
        createdAt: today,
      );
      await db.insert('daily_logs', todayLog.toMap());
    }

    // Get current week's plan
    final weekStart = _getWeekStart(today);
    final planMaps = await db.query(
      'plans',
      where: 'user_id = ? AND week_start = ?',
      whereArgs: [user.userId, weekStart.toIso8601String().split('T')[0]],
      limit: 1,
    );

    PlanModel? currentPlan;
    if (planMaps.isNotEmpty) {
      currentPlan = PlanModel.fromMap(planMaps.first);
    }

    // Build tasks from plan
    final tasks = _buildTasksFromPlan(currentPlan, today, todayLog);

    // Calculate adherence score
    final adherenceScore = todayLog.calculateAdherenceScore();
    
    // Update adherence score in log
    if (todayLog.adherenceScore != adherenceScore) {
      await db.update(
        'daily_logs',
        {'adherence_score': adherenceScore},
        where: 'log_id = ?',
        whereArgs: [todayLog.logId],
      );
    }

    return {
      'adherenceScore': adherenceScore,
      'tasks': tasks,
    };
  }

  List<TaskItem> _buildTasksFromPlan(
    PlanModel? plan,
    DateTime today,
    DailyLogModel log,
  ) {
    final tasks = <TaskItem>[];
    final dayName = _getDayName(today.weekday);

    if (plan != null) {
      final dayPlan = plan.getDayPlan(dayName);
      if (dayPlan != null) {
        // Add meal tasks
        for (final meal in dayPlan.diet) {
          final mealType = _extractMealType(meal);
          final completed = _isMealCompleted(mealType, log);
          tasks.add(TaskItem(
            title: meal,
            subtitle: mealType,
            completed: completed,
            type: TaskType.meal,
          ));
        }

        // Add exercise tasks
        for (final exercise in dayPlan.exercise) {
          final completed = log.exerciseCompleted;
          tasks.add(TaskItem(
            title: exercise,
            completed: completed,
            type: TaskType.exercise,
          ));
        }
      }
    } else {
      // Default tasks if no plan
      tasks.addAll([
        TaskItem(
          title: 'Breakfast',
          subtitle: 'Log your breakfast',
          completed: log.mealBreakfast != null,
          type: TaskType.meal,
        ),
        TaskItem(
          title: 'Lunch',
          subtitle: 'Log your lunch',
          completed: log.mealLunch != null,
          type: TaskType.meal,
        ),
        TaskItem(
          title: 'Dinner',
          subtitle: 'Log your dinner',
          completed: log.mealDinner != null,
          type: TaskType.meal,
        ),
        TaskItem(
          title: 'Exercise',
          subtitle: 'Complete your workout',
          completed: log.exerciseCompleted,
          type: TaskType.exercise,
        ),
      ]);
    }

    // Add steps task
    tasks.add(TaskItem(
      title: 'Steps',
      subtitle: '${log.steps} / ${log.stepGoal} steps',
      completed: log.steps >= log.stepGoal,
      type: TaskType.steps,
    ));

    return tasks;
  }

  String _getDayName(int weekday) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[weekday - 1];
  }

  DateTime _getWeekStart(DateTime date) {
    final daysFromMonday = date.weekday - 1;
    return date.subtract(Duration(days: daysFromMonday));
  }

  String _extractMealType(String meal) {
    final lower = meal.toLowerCase();
    if (lower.contains('breakfast')) return 'Breakfast';
    if (lower.contains('lunch')) return 'Lunch';
    if (lower.contains('dinner')) return 'Dinner';
    if (lower.contains('pre-workout') || lower.contains('pre workout')) return 'Pre-workout';
    return 'Meal';
  }

  bool _isMealCompleted(String mealType, DailyLogModel log) {
    switch (mealType.toLowerCase()) {
      case 'breakfast':
        return log.mealBreakfast != null && log.mealBreakfast!.isNotEmpty;
      case 'lunch':
        return log.mealLunch != null && log.mealLunch!.isNotEmpty;
      case 'dinner':
        return log.mealDinner != null && log.mealDinner!.isNotEmpty;
      case 'pre-workout':
        return log.mealPreWorkout != null && log.mealPreWorkout!.isNotEmpty;
      default:
        return false;
    }
  }
}

