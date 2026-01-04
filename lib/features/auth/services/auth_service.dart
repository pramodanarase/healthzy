import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/models/user_model.dart';
import 'dart:math';

/// Simple authentication service
/// Handles OTP generation, verification, and session management
class AuthService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  
  // For demo: Store OTP in memory (in production, use Google Sheets)
  final Map<String, String> _otpStore = {}; // phone -> otp
  
  /// Generate and store OTP
  Future<String> generateOTP(String phone) async {
    // Generate 6-digit OTP
    final otp = (100000 + Random().nextInt(900000)).toString();
    
    // Store OTP (in production, save to Google Sheets)
    _otpStore[phone] = otp;
    
    // TODO: Send OTP via SMS gateway
    // For now, return OTP for testing
    // In production, send via SMS gateway
    
    return otp;
  }
  
  /// Verify OTP
  Future<bool> verifyOTP(String phone, String otp) async {
    final storedOTP = _otpStore[phone];
    if (storedOTP == null || storedOTP != otp) {
      return false;
    }
    
    // Clear OTP after verification
    _otpStore.remove(phone);
    return true;
  }
  
  /// Check if user exists
  Future<UserModel?> getUserByPhone(String phone) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'users',
      where: 'phone = ?',
      whereArgs: [phone],
      limit: 1,
    );
    
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }
  
  /// Create new user
  Future<UserModel> createUser(String phone) async {
    final db = await _dbHelper.database;
    final userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
    
    final user = UserModel(
      userId: userId,
      phone: phone,
      createdAt: DateTime.now(),
      lastActive: DateTime.now(),
    );
    
    await db.insert('users', user.toMap());
    return user;
  }
  
  /// Save session
  Future<void> saveSession(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user_id', userId);
  }
  
  /// Get current user ID
  Future<String?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('current_user_id');
  }
  
  /// Get current user
  Future<UserModel?> getCurrentUser() async {
    final userId = await getCurrentUserId();
    if (userId == null) return null;
    
    final db = await _dbHelper.database;
    final maps = await db.query(
      'users',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }
  
  /// Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user_id');
  }
  
  /// Update last active
  Future<void> updateLastActive(String userId) async {
    final db = await _dbHelper.database;
    await db.update(
      'users',
      {'last_active': DateTime.now().toIso8601String()},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}

