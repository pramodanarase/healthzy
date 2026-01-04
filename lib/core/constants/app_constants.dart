/// App-wide constants
class AppConstants {
  // App Info
  static const String appName = 'Healthzy';
  static const String appTagline = 'Be Wealthy, Be Healthzy.';
  
  // Commitment Fee
  static const double commitmentFee = 50.0; // ₹50
  
  // Default Values
  static const int defaultStepGoal = 5000;
  static const int syncIntervalMinutes = 5;
  
  // Meal Types
  static const List<String> mealTypes = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Pre-workout',
  ];
  
  // Activity Levels
  static const List<String> activityLevels = [
    'Sedentary',
    'Lightly Active',
    'Moderately Active',
    'Very Active',
  ];
  
  // Subscription Plans
  static const Map<String, String> subscriptionPlans = {
    '2_month': 'Kickstarter (2 Months)',
    '3_month': 'Transformation (3 Months)',
    '6_month': 'Lifestyle Change (6 Months)',
    'yearly': 'Maintenance (Yearly)',
  };
  
  // Traffic Light Thresholds
  static const int greenThreshold = 80; // Adherence score >= 80%
  static const int yellowThreshold = 50; // Adherence score >= 50%
  // Below 50% is red
  
  // Days of Week
  static const List<String> daysOfWeek = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
}

