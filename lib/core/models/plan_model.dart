/// Plan model - represents weekly plan for a user
class PlanModel {
  final String planId;
  final String userId;
  final DateTime weekStart;
  final DateTime weekEnd;
  final DayPlan? monday;
  final DayPlan? tuesday;
  final DayPlan? wednesday;
  final DayPlan? thursday;
  final DayPlan? friday;
  final DayPlan? saturday;
  final DayPlan? sunday;
  final String? createdBy;
  final DateTime? createdAt;
  final DateTime? lastModified;
  final bool synced;

  PlanModel({
    required this.planId,
    required this.userId,
    required this.weekStart,
    required this.weekEnd,
    this.monday,
    this.tuesday,
    this.wednesday,
    this.thursday,
    this.friday,
    this.saturday,
    this.sunday,
    this.createdBy,
    this.createdAt,
    this.lastModified,
    this.synced = false,
  });

  DayPlan? getDayPlan(String dayName) {
    switch (dayName.toLowerCase()) {
      case 'monday':
        return monday;
      case 'tuesday':
        return tuesday;
      case 'wednesday':
        return wednesday;
      case 'thursday':
        return thursday;
      case 'friday':
        return friday;
      case 'saturday':
        return saturday;
      case 'sunday':
        return sunday;
      default:
        return null;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'plan_id': planId,
      'user_id': userId,
      'week_start': weekStart.toIso8601String().split('T')[0],
      'week_end': weekEnd.toIso8601String().split('T')[0],
      'monday_diet': monday?.diet != null ? _encodeList(monday!.diet) : null,
      'monday_exercise': monday?.exercise != null ? _encodeList(monday!.exercise) : null,
      'tuesday_diet': tuesday?.diet != null ? _encodeList(tuesday!.diet) : null,
      'tuesday_exercise': tuesday?.exercise != null ? _encodeList(tuesday!.exercise) : null,
      'wednesday_diet': wednesday?.diet != null ? _encodeList(wednesday!.diet) : null,
      'wednesday_exercise': wednesday?.exercise != null ? _encodeList(wednesday!.exercise) : null,
      'thursday_diet': thursday?.diet != null ? _encodeList(thursday!.diet) : null,
      'thursday_exercise': thursday?.exercise != null ? _encodeList(thursday!.exercise) : null,
      'friday_diet': friday?.diet != null ? _encodeList(friday!.diet) : null,
      'friday_exercise': friday?.exercise != null ? _encodeList(friday!.exercise) : null,
      'saturday_diet': saturday?.diet != null ? _encodeList(saturday!.diet) : null,
      'saturday_exercise': saturday?.exercise != null ? _encodeList(saturday!.exercise) : null,
      'sunday_diet': sunday?.diet != null ? _encodeList(sunday!.diet) : null,
      'sunday_exercise': sunday?.exercise != null ? _encodeList(sunday!.exercise) : null,
      'created_by': createdBy,
      'created_at': createdAt?.toIso8601String(),
      'last_modified': lastModified?.toIso8601String(),
      'synced': synced ? 1 : 0,
    };
  }

  factory PlanModel.fromMap(Map<String, dynamic> map) {
    return PlanModel(
      planId: map['plan_id'] as String,
      userId: map['user_id'] as String,
      weekStart: DateTime.parse(map['week_start'] as String),
      weekEnd: DateTime.parse(map['week_end'] as String),
      monday: _decodeDayPlan(map['monday_diet'], map['monday_exercise']),
      tuesday: _decodeDayPlan(map['tuesday_diet'], map['tuesday_exercise']),
      wednesday: _decodeDayPlan(map['wednesday_diet'], map['wednesday_exercise']),
      thursday: _decodeDayPlan(map['thursday_diet'], map['thursday_exercise']),
      friday: _decodeDayPlan(map['friday_diet'], map['friday_exercise']),
      saturday: _decodeDayPlan(map['saturday_diet'], map['saturday_exercise']),
      sunday: _decodeDayPlan(map['sunday_diet'], map['sunday_exercise']),
      createdBy: map['created_by'] as String?,
      createdAt: map['created_at'] != null ? DateTime.parse(map['created_at']) : null,
      lastModified: map['last_modified'] != null ? DateTime.parse(map['last_modified']) : null,
      synced: (map['synced'] as int? ?? 0) == 1,
    );
  }

  static String _encodeList(List<String> list) {
    return list.join('|||'); // Simple separator
  }

  static List<String> _decodeList(String? encoded) {
    if (encoded == null || encoded.isEmpty) return [];
    return encoded.split('|||');
  }

  static DayPlan? _decodeDayPlan(String? diet, String? exercise) {
    if (diet == null && exercise == null) return null;
    return DayPlan(
      diet: _decodeList(diet),
      exercise: _decodeList(exercise),
    );
  }
}

/// Represents a single day's plan
class DayPlan {
  final List<String> diet;
  final List<String> exercise;

  DayPlan({
    required this.diet,
    required this.exercise,
  });
}

