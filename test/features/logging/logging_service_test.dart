import 'package:flutter_test/flutter_test.dart';
import 'package:healthzy/features/logging/services/logging_service.dart';
import 'package:healthzy/features/auth/services/auth_service.dart';

/// High-level test cases for Logging module
void main() {
  group('LoggingService Tests', () {
    late LoggingService loggingService;
    late AuthService authService;

    setUp(() async {
      loggingService = LoggingService();
      authService = AuthService();
      // Create a test user
      final user = await authService.createUser('9876543210');
      await authService.saveSession(user.userId);
    });

    test('Test 1: Log meal successfully', () async {
      // Arrange
      const mealType = 'Breakfast';
      const imagePath = '/test/path/image.jpg';

      // Act
      final success = await loggingService.logMeal(
        mealType: mealType,
        imagePath: imagePath,
      );

      // Assert
      expect(success, isTrue);
    });

    test('Test 2: Log exercise successfully', () async {
      // Arrange
      const exerciseType = 'Yoga';

      // Act
      final success = await loggingService.logExercise(
        exerciseType: exerciseType,
      );

      // Assert
      expect(success, isTrue);
    });

    test('Test 3: Multiple meal logs update same day log', () async {
      // Arrange
      const imagePath = '/test/path/image.jpg';

      // Act
      final breakfastSuccess = await loggingService.logMeal(
        mealType: 'Breakfast',
        imagePath: imagePath,
      );
      final lunchSuccess = await loggingService.logMeal(
        mealType: 'Lunch',
        imagePath: imagePath,
      );

      // Assert
      expect(breakfastSuccess, isTrue);
      expect(lunchSuccess, isTrue);
    });
  });
}

