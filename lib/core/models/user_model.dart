/// User model - represents a client/user
class UserModel {
  final String userId;
  final String phone;
  final String? name;
  final int? age;
  final double? height;
  final double? weight;
  final double? targetWeight;
  final String? medicalHistory;
  final String? allergies;
  final String? wakeTime;
  final String? bedTime;
  final String? activityLevel;
  final String? medicalReports;
  final bool commitmentFeePaid;
  final DateTime? paymentDate;
  final String? subscriptionStatus;
  final String? subscriptionPlan;
  final DateTime? subscriptionStart;
  final DateTime? subscriptionExpiry;
  final String? assignedCoach;
  final DateTime? assignedDate;
  final DateTime? createdAt;
  final DateTime? lastActive;

  UserModel({
    required this.userId,
    required this.phone,
    this.name,
    this.age,
    this.height,
    this.weight,
    this.targetWeight,
    this.medicalHistory,
    this.allergies,
    this.wakeTime,
    this.bedTime,
    this.activityLevel,
    this.medicalReports,
    this.commitmentFeePaid = false,
    this.paymentDate,
    this.subscriptionStatus,
    this.subscriptionPlan,
    this.subscriptionStart,
    this.subscriptionExpiry,
    this.assignedCoach,
    this.assignedDate,
    this.createdAt,
    this.lastActive,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'phone': phone,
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
      'commitment_fee_paid': commitmentFeePaid ? 1 : 0,
      'payment_date': paymentDate?.toIso8601String(),
      'subscription_status': subscriptionStatus,
      'subscription_plan': subscriptionPlan,
      'subscription_start': subscriptionStart?.toIso8601String(),
      'subscription_expiry': subscriptionExpiry?.toIso8601String(),
      'assigned_coach': assignedCoach,
      'assigned_date': assignedDate?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'last_active': lastActive?.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userId: map['user_id'] as String,
      phone: map['phone'] as String,
      name: map['name'] as String?,
      age: map['age'] as int?,
      height: map['height'] != null ? (map['height'] as num).toDouble() : null,
      weight: map['weight'] != null ? (map['weight'] as num).toDouble() : null,
      targetWeight: map['target_weight'] != null ? (map['target_weight'] as num).toDouble() : null,
      medicalHistory: map['medical_history'] as String?,
      allergies: map['allergies'] as String?,
      wakeTime: map['wake_time'] as String?,
      bedTime: map['bed_time'] as String?,
      activityLevel: map['activity_level'] as String?,
      medicalReports: map['medical_reports'] as String?,
      commitmentFeePaid: (map['commitment_fee_paid'] as int? ?? 0) == 1,
      paymentDate: map['payment_date'] != null ? DateTime.parse(map['payment_date']) : null,
      subscriptionStatus: map['subscription_status'] as String?,
      subscriptionPlan: map['subscription_plan'] as String?,
      subscriptionStart: map['subscription_start'] != null ? DateTime.parse(map['subscription_start']) : null,
      subscriptionExpiry: map['subscription_expiry'] != null ? DateTime.parse(map['subscription_expiry']) : null,
      assignedCoach: map['assigned_coach'] as String?,
      assignedDate: map['assigned_date'] != null ? DateTime.parse(map['assigned_date']) : null,
      createdAt: map['created_at'] != null ? DateTime.parse(map['created_at']) : null,
      lastActive: map['last_active'] != null ? DateTime.parse(map['last_active']) : null,
    );
  }

  UserModel copyWith({
    String? userId,
    String? phone,
    String? name,
    int? age,
    double? height,
    double? weight,
    double? targetWeight,
    String? medicalHistory,
    String? allergies,
    String? wakeTime,
    String? bedTime,
    String? activityLevel,
    String? medicalReports,
    bool? commitmentFeePaid,
    DateTime? paymentDate,
    String? subscriptionStatus,
    String? subscriptionPlan,
    DateTime? subscriptionStart,
    DateTime? subscriptionExpiry,
    String? assignedCoach,
    DateTime? assignedDate,
    DateTime? createdAt,
    DateTime? lastActive,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      phone: phone ?? this.phone,
      name: name ?? this.name,
      age: age ?? this.age,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      targetWeight: targetWeight ?? this.targetWeight,
      medicalHistory: medicalHistory ?? this.medicalHistory,
      allergies: allergies ?? this.allergies,
      wakeTime: wakeTime ?? this.wakeTime,
      bedTime: bedTime ?? this.bedTime,
      activityLevel: activityLevel ?? this.activityLevel,
      medicalReports: medicalReports ?? this.medicalReports,
      commitmentFeePaid: commitmentFeePaid ?? this.commitmentFeePaid,
      paymentDate: paymentDate ?? this.paymentDate,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
      subscriptionStart: subscriptionStart ?? this.subscriptionStart,
      subscriptionExpiry: subscriptionExpiry ?? this.subscriptionExpiry,
      assignedCoach: assignedCoach ?? this.assignedCoach,
      assignedDate: assignedDate ?? this.assignedDate,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
    );
  }
}

