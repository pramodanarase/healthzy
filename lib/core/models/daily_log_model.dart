/// Daily log model - represents user's daily activities
class DailyLogModel {
  final String logId;
  final String userId;
  final DateTime date;
  final String? mealBreakfast;
  final String? mealBreakfastTime;
  final String? mealLunch;
  final String? mealLunchTime;
  final String? mealDinner;
  final String? mealDinnerTime;
  final String? mealPreWorkout;
  final String? mealPreWorkoutTime;
  final int steps;
  final int stepGoal;
  final bool yogaCompleted;
  final String? yogaVideo;
  final bool exerciseCompleted;
  final String? exerciseType;
  final String? exerciseProof;
  final String? mood;
  final int adherenceScore;
  final DateTime? createdAt;
  final bool synced;

  DailyLogModel({
    required this.logId,
    required this.userId,
    required this.date,
    this.mealBreakfast,
    this.mealBreakfastTime,
    this.mealLunch,
    this.mealLunchTime,
    this.mealDinner,
    this.mealDinnerTime,
    this.mealPreWorkout,
    this.mealPreWorkoutTime,
    this.steps = 0,
    this.stepGoal = 5000,
    this.yogaCompleted = false,
    this.yogaVideo,
    this.exerciseCompleted = false,
    this.exerciseType,
    this.exerciseProof,
    this.mood,
    this.adherenceScore = 0,
    this.createdAt,
    this.synced = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'log_id': logId,
      'user_id': userId,
      'date': date.toIso8601String().split('T')[0], // YYYY-MM-DD
      'meal_breakfast': mealBreakfast,
      'meal_breakfast_time': mealBreakfastTime,
      'meal_lunch': mealLunch,
      'meal_lunch_time': mealLunchTime,
      'meal_dinner': mealDinner,
      'meal_dinner_time': mealDinnerTime,
      'meal_pre_workout': mealPreWorkout,
      'meal_pre_workout_time': mealPreWorkoutTime,
      'steps': steps,
      'step_goal': stepGoal,
      'yoga_completed': yogaCompleted ? 1 : 0,
      'yoga_video': yogaVideo,
      'exercise_completed': exerciseCompleted ? 1 : 0,
      'exercise_type': exerciseType,
      'exercise_proof': exerciseProof,
      'mood': mood,
      'adherence_score': adherenceScore,
      'created_at': createdAt?.toIso8601String(),
      'synced': synced ? 1 : 0,
    };
  }

  factory DailyLogModel.fromMap(Map<String, dynamic> map) {
    return DailyLogModel(
      logId: map['log_id'] as String,
      userId: map['user_id'] as String,
      date: DateTime.parse(map['date'] as String),
      mealBreakfast: map['meal_breakfast'] as String?,
      mealBreakfastTime: map['meal_breakfast_time'] as String?,
      mealLunch: map['meal_lunch'] as String?,
      mealLunchTime: map['meal_lunch_time'] as String?,
      mealDinner: map['meal_dinner'] as String?,
      mealDinnerTime: map['meal_dinner_time'] as String?,
      mealPreWorkout: map['meal_pre_workout'] as String?,
      mealPreWorkoutTime: map['meal_pre_workout_time'] as String?,
      steps: map['steps'] as int? ?? 0,
      stepGoal: map['step_goal'] as int? ?? 5000,
      yogaCompleted: (map['yoga_completed'] as int? ?? 0) == 1,
      yogaVideo: map['yoga_video'] as String?,
      exerciseCompleted: (map['exercise_completed'] as int? ?? 0) == 1,
      exerciseType: map['exercise_type'] as String?,
      exerciseProof: map['exercise_proof'] as String?,
      mood: map['mood'] as String?,
      adherenceScore: map['adherence_score'] as int? ?? 0,
      createdAt: map['created_at'] != null ? DateTime.parse(map['created_at']) : null,
      synced: (map['synced'] as int? ?? 0) == 1,
    );
  }

  /// Calculate adherence score based on completed tasks
  int calculateAdherenceScore() {
    int completed = 0;
    int total = 0;

    // Meals (4 possible)
    if (mealBreakfast != null && mealBreakfast!.isNotEmpty) completed++;
    total++;
    if (mealLunch != null && mealLunch!.isNotEmpty) completed++;
    total++;
    if (mealDinner != null && mealDinner!.isNotEmpty) completed++;
    total++;
    if (mealPreWorkout != null && mealPreWorkout!.isNotEmpty) completed++;
    total++;

    // Steps (1 task)
    if (steps >= stepGoal) completed++;
    total++;

    // Yoga (1 task)
    if (yogaCompleted) completed++;
    total++;

    // Exercise (1 task)
    if (exerciseCompleted) completed++;
    total++;

    return total > 0 ? ((completed / total) * 100).round() : 0;
  }
}

