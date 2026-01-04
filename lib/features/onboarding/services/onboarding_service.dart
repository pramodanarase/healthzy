import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/models/user_model.dart';
import '../../auth/services/auth_service.dart';

/// Onboarding service - handles payment and anamnesis
class OnboardingService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final AuthService _authService = AuthService();

  /// Mark payment as complete
  Future<bool> markPaymentComplete() async {
    try {
      final user = await _authService.getCurrentUser();
      if (user == null) return false;

      final db = await _dbHelper.database;
      await db.update(
        'users',
        {
          'commitment_fee_paid': 1,
          'payment_date': DateTime.now().toIso8601String(),
        },
        where: 'user_id = ?',
        whereArgs: [user.userId],
      );

      return true;
    } catch (e) {
      print('Error marking payment: $e');
      return false;
    }
  }

  /// Save anamnesis (health intake) data
  Future<bool> saveAnamnesis({
    required String name,
    required int age,
    required double height,
    required double weight,
    required double targetWeight,
    String? medicalHistory,
    String? allergies,
    required String wakeTime,
    required String bedTime,
    required String activityLevel,
    String? medicalReports,
  }) async {
    try {
      final user = await _authService.getCurrentUser();
      if (user == null) return false;

      final db = await _dbHelper.database;
      await db.update(
        'users',
        {
          'name': name,
          'age': age,
          'height': height,
          'weight': weight,
          'target_weight': targetWeight,
          'medical_history': medicalHistory,
          'allergies': allergies,
          'wake_time': wakeTime,
          'bed_time': bedTime,
          'activity_level': activityLevel,
          'medical_reports': medicalReports,
        },
        where: 'user_id = ?',
        whereArgs: [user.userId],
      );

      return true;
    } catch (e) {
      print('Error saving anamnesis: $e');
      return false;
    }
  }
}

