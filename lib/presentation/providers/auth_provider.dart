import 'package:flutter/foundation.dart';
import '../../domain/models/user_model.dart';
import '../../domain/models/enums.dart';
import '../../data/repositories/auth_repository.dart';
import '../../core/utils/session_manager.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;

  AuthState _authState = AuthState.uninitialized;
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;
  bool _isDisposed = false;

  AuthProvider(this._repository) {
    _checkInitialSession();
  }

  AuthState get authState => _authState;
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _authState == AuthState.authenticated;

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  Future<void> _checkInitialSession() async {
    _isLoading = true;
    _safeNotifyListeners();

    final isLoggedIn = await SessionManager.isLoggedIn();
    if (_isDisposed) return;

    if (isLoggedIn) {
      _currentUser = UserModel(
        id: 'local',
        email: 'user@paylock.com',
        name: 'Saved User',
        deviceId: 'DEV-123',
      );
      _authState = AuthState.authenticated;
      // Triggers heartbeat initialization
      await SessionManager.updateLastPingTime();
    } else {
      _authState = AuthState.unauthenticated;
    }

    _isLoading = false;
    _safeNotifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    _safeNotifyListeners();

    try {
      final user = await _repository.login(email, password);
      if (_isDisposed) return false;

      if (user != null) {
        _currentUser = user;
        _authState = AuthState.authenticated;
        _isLoading = false;
        _safeNotifyListeners();
        return true;
      } else {
        _error = 'Invalid email or password';
        _authState = AuthState.unauthenticated;
      }
    } catch (e) {
      _error = 'An error occurred during login.';
      _authState = AuthState.unauthenticated;
    }

    _isLoading = false;
    _safeNotifyListeners();
    return false;
  }

  Future<void> logout() async {
    _isLoading = true;
    _safeNotifyListeners();

    await _repository.logout();
    if (_isDisposed) return;

    _currentUser = null;
    _authState = AuthState.unauthenticated;

    _isLoading = false;
    _safeNotifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
