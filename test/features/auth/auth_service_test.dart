import 'package:flutter_test/flutter_test.dart';
import 'package:healthzy/features/auth/services/auth_service.dart';

/// High-level test cases for Authentication module
void main() {
  group('AuthService Tests', () {
    late AuthService authService;

    setUp(() {
      authService = AuthService();
    });

    test('Test 1: Generate and verify OTP successfully', () async {
      // Arrange
      const phone = '9876543210';

      // Act
      final otp = await authService.generateOTP(phone);
      final isValid = await authService.verifyOTP(phone, otp);

      // Assert
      expect(otp, isNotEmpty);
      expect(otp.length, equals(6));
      expect(isValid, isTrue);
    });

    test('Test 2: Verify OTP fails with wrong code', () async {
      // Arrange
      const phone = '9876543210';
      await authService.generateOTP(phone);

      // Act
      final isValid = await authService.verifyOTP(phone, '000000');

      // Assert
      expect(isValid, isFalse);
    });

    test('Test 3: Create user and retrieve session', () async {
      // Arrange
      const phone = '9876543211';

      // Act
      final user = await authService.createUser(phone);
      await authService.saveSession(user.userId);
      final currentUserId = await authService.getCurrentUserId();
      final currentUser = await authService.getCurrentUser();

      // Assert
      expect(user.phone, equals(phone));
      expect(currentUserId, equals(user.userId));
      expect(currentUser, isNotNull);
      expect(currentUser?.userId, equals(user.userId));
    });
  });
}

