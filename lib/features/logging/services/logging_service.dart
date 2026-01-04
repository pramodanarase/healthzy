import 'package:uuid/uuid.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/models/daily_log_model.dart';
import '../../auth/services/auth_service.dart';

/// Logging service - handles food and exercise logging
class LoggingService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final AuthService _authService = AuthService();
  final _uuid = const Uuid();

  /// Log a meal
  Future<bool> logMeal({
    required String mealType,
    required String imagePath,
  }) async {
    try {
      final user = await _authService.getCurrentUser();
      if (user == null) return false;

      final today = DateTime.now();
      final todayStr = today.toIso8601String().split('T')[0];

      final db = await _dbHelper.database;

      // Check if log exists for today
      final existingLogs = await db.query(
        'daily_logs',
        where: 'user_id = ? AND date = ?',
        whereArgs: [user.userId, todayStr],
        limit: 1,
      );

      final now = DateTime.now();
      final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      Map<String, dynamic> updateData = {};
      String? mealField;
      String? timeField;

      switch (mealType.toLowerCase()) {
        case 'breakfast':
          mealField = 'meal_breakfast';
          timeField = 'meal_breakfast_time';
          break;
        case 'lunch':
          mealField = 'meal_lunch';
          timeField = 'meal_lunch_time';
          break;
        case 'dinner':
          mealField = 'meal_dinner';
          timeField = 'meal_dinner_time';
          break;
        case 'pre-workout':
          mealField = 'meal_pre_workout';
          timeField = 'meal_pre_workout_time';
          break;
      }

      if (mealField == null || timeField == null) return false;

      updateData[mealField] = imagePath; // Store local path for now
      updateData[timeField!] = timeStr;
      updateData['synced'] = 0; // Mark as not synced

      if (existingLogs.isEmpty) {
        // Create new log
        final logId = 'log_${_uuid.v4()}';
        final log = DailyLogModel(
          logId: logId,
          userId: user.userId,
          date: today,
          createdAt: now,
        );
        final logMap = log.toMap();
        logMap.addAll(updateData);
        await db.insert('daily_logs', logMap);
      } else {
        // Update existing log
        await db.update(
          'daily_logs',
          updateData,
          where: 'user_id = ? AND date = ?',
          whereArgs: [user.userId, todayStr],
        );
      }

      // Recalculate adherence score
      await _recalculateAdherence(user.userId, todayStr);

      return true;
    } catch (e) {
      // Error logging meal
      return false;
    }
  }

  /// Log exercise
  Future<bool> logExercise({
    required String exerciseType,
  }) async {
    try {
      final user = await _authService.getCurrentUser();
      if (user == null) return false;

      final today = DateTime.now();
      final todayStr = today.toIso8601String().split('T')[0];

      final db = await _dbHelper.database;

      // Check if log exists
      final existingLogs = await db.query(
        'daily_logs',
        where: 'user_id = ? AND date = ?',
        whereArgs: [user.userId, todayStr],
        limit: 1,
      );

      final updateData = {
        'exercise_completed': 1,
        'exercise_type': exerciseType,
        'synced': 0,
      };

      if (existingLogs.isEmpty) {
        final logId = 'log_${_uuid.v4()}';
        final log = DailyLogModel(
          logId: logId,
          userId: user.userId,
          date: today,
          createdAt: DateTime.now(),
        );
        final logMap = log.toMap();
        logMap.addAll(updateData);
        await db.insert('daily_logs', logMap);
      } else {
        await db.update(
          'daily_logs',
          updateData,
          where: 'user_id = ? AND date = ?',
          whereArgs: [user.userId, todayStr],
        );
      }

      await _recalculateAdherence(user.userId, todayStr);
      return true;
    } catch (e) {
      // Error logging exercise
      return false;
    }
  }

  /// Recalculate adherence score
  Future<void> _recalculateAdherence(String userId, String date) async {
    final db = await _dbHelper.database;
    final logs = await db.query(
      'daily_logs',
      where: 'user_id = ? AND date = ?',
      whereArgs: [userId, date],
      limit: 1,
    );

    if (logs.isEmpty) return;

    final log = DailyLogModel.fromMap(logs.first);
    final score = log.calculateAdherenceScore();

    await db.update(
      'daily_logs',
      {'adherence_score': score},
      where: 'user_id = ? AND date = ?',
      whereArgs: [userId, date],
    );
  }
}

