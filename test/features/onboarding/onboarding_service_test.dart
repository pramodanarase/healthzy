import 'package:flutter_test/flutter_test.dart';
import 'package:healthzy/features/onboarding/services/onboarding_service.dart';
import 'package:healthzy/features/auth/services/auth_service.dart';

/// High-level test cases for Onboarding module
void main() {
  group('OnboardingService Tests', () {
    late OnboardingService onboardingService;
    late AuthService authService;

    setUp(() async {
      onboardingService = OnboardingService();
      authService = AuthService();
      // Create a test user
      final user = await authService.createUser('9876543210');
      await authService.saveSession(user.userId);
    });

    test('Test 1: Mark payment as complete', () async {
      // Act
      final success = await onboardingService.markPaymentComplete();
      final user = await authService.getCurrentUser();

      // Assert
      expect(success, isTrue);
      expect(user?.commitmentFeePaid, isTrue);
      expect(user?.paymentDate, isNotNull);
    });

    test('Test 2: Save anamnesis data successfully', () async {
      // Act
      final success = await onboardingService.saveAnamnesis(
        name: 'Test User',
        age: 30,
        height: 170.0,
        weight: 75.0,
        targetWeight: 70.0,
        medicalHistory: 'None',
        allergies: 'Peanuts',
        wakeTime: '06:00',
        bedTime: '22:00',
        activityLevel: 'Moderately Active',
      );

      final user = await authService.getCurrentUser();

      // Assert
      expect(success, isTrue);
      expect(user?.name, equals('Test User'));
      expect(user?.age, equals(30));
      expect(user?.height, equals(170.0));
      expect(user?.weight, equals(75.0));
      expect(user?.targetWeight, equals(70.0));
    });

    test('Test 3: Save anamnesis with minimal data', () async {
      // Act
      final success = await onboardingService.saveAnamnesis(
        name: 'Minimal User',
        age: 25,
        height: 165.0,
        weight: 60.0,
        targetWeight: 55.0,
        wakeTime: '07:00',
        bedTime: '23:00',
        activityLevel: 'Sedentary',
      );

      // Assert
      expect(success, isTrue);
    });
  });
}

