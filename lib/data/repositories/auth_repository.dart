import '../../domain/models/user_model.dart';
import '../../core/utils/session_manager.dart';

/// Repository for handling authentication operations.
class AuthRepository {
  /// Authenticates the user and returns a UserModel if successful.
  Future<UserModel?> login(String email, String password) async {
    // TODO: Replace with actual API call
    await Future.delayed(const Duration(seconds: 2)); // Simulate network delay
    
    if (email == 'test@paylock.com' && password == 'password') {
      final user = UserModel(
        id: '12345',
        email: email,
        name: 'Test User',
        deviceId: 'DEV-987654321',
      );
      // Save session locally
      await SessionManager.saveLoginSession('dummy_auth_token_xyz');
      return user;
    }
    return null; // Login failed
  }

  /// Logs out the user.
  Future<void> logout() async {
    await SessionManager.clearSession();
    // TODO: Notify backend if necessary
  }
}
