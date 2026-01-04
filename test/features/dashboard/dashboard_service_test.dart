import 'package:flutter_test/flutter_test.dart';
import 'package:healthzy/features/dashboard/services/dashboard_service.dart';
import 'package:healthzy/features/auth/services/auth_service.dart';

/// High-level test cases for Dashboard module
void main() {
  group('DashboardService Tests', () {
    late DashboardService dashboardService;
    late AuthService authService;

    setUp(() async {
      dashboardService = DashboardService();
      authService = AuthService();
      // Create a test user
      final user = await authService.createUser('9876543210');
      await authService.saveSession(user.userId);
    });

    test('Test 1: Get today data returns valid structure', () async {
      // Act
      final data = await dashboardService.getTodayData();

      // Assert
      expect(data, isNotNull);
      expect(data.containsKey('adherenceScore'), isTrue);
      expect(data.containsKey('tasks'), isTrue);
      expect(data['adherenceScore'], isA<int>());
      expect(data['tasks'], isA<List>());
    });

    test('Test 2: Adherence score is between 0 and 100', () async {
      // Act
      final data = await dashboardService.getTodayData();
      final score = data['adherenceScore'] as int;

      // Assert
      expect(score, greaterThanOrEqualTo(0));
      expect(score, lessThanOrEqualTo(100));
    });

    test('Test 3: Tasks list is not null', () async {
      // Act
      final data = await dashboardService.getTodayData();
      final tasks = data['tasks'] as List;

      // Assert
      expect(tasks, isNotNull);
      expect(tasks, isA<List>());
    });
  });
}

