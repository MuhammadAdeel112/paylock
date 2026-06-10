import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/loan_data.dart';
import '../../domain/models/enums.dart';
import '../../core/utils/native_bridge.dart';
import '../../core/utils/session_manager.dart';
import '../../core/utils/fcm_service.dart';

class DeviceStatusProvider extends ChangeNotifier {
  LoanData? _loanData;
  DeviceState _deviceState = DeviceState.active;
  bool _isLoading = false;
  String? _error;
  bool _isDisposed = false;

  Timer? _heartbeatTimer;
  StreamSubscription<String>? _fcmSubscription;

  DeviceStatusProvider() {
    _initialize();
  }

  LoanData? get loanData => _loanData;
  DeviceState get deviceState => _deviceState;
  bool get isLocked => _deviceState == DeviceState.locked;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _initialize() {
    _checkBackgroundTriggers();
    _startHeartbeatMonitor();
    _listenToFcmStream();
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  /// Listens to the global FCM stream to react instantly to push commands.
  void _listenToFcmStream() {
    _fcmSubscription = fcmActionStreamController.stream.listen((action) {
      if (_isDisposed) return;
      if (action == 'LOCK') {
        enforceLock();
      } else if (action == 'UNLOCK') {
        releaseLock();
      }
    });
  }

  /// Starts a periodic timer to check if 24 hours have passed without server ping.
  void _startHeartbeatMonitor() {
    // Check every hour or every few minutes depending on strictness.
    // We'll check every 15 minutes in this implementation.
    _heartbeatTimer = Timer.periodic(const Duration(minutes: 15), (
      timer,
    ) async {
      if (_isDisposed) return;
      final isTriggered = await SessionManager.isOfflineLockTriggered();
      if (isTriggered && !isLocked) {
        debugPrint('Heartbeat: Offline Lock Triggered!');
        enforceLock();
      }
    });
  }

  /// Checks if a background FCM isolate left a 'LOCKED' flag in SharedPreferences.
  Future<void> _checkBackgroundTriggers() async {
    final prefs = await SharedPreferences.getInstance();
    if (_isDisposed) return;

    final bgLock = prefs.getString('bg_lock_trigger');

    if (bgLock == 'LOCKED') {
      await prefs.remove('bg_lock_trigger');
      enforceLock();
    } else {
      // Normal flow: Ping backend for actual status
      await pingServerStatus();
    }
  }

  /// Simulates a ping to the backend to get current loan/lock status.
  Future<void> pingServerStatus() async {
    _isLoading = true;
    _safeNotifyListeners();

    try {
      // TODO: Replace with real API call
      await Future.delayed(const Duration(seconds: 1)); // Network simulation
      if (_isDisposed) return;

      // Update local ping timestamp
      await SessionManager.updateLastPingTime();

      // Dummy Backend Response parsing
      _deviceState = DeviceState.active;
      _loanData = LoanData(
        loanId: 'L-998877',
        totalAmount: 50000,
        paidAmount: 20000,
        remainingDues: 30000,
        nextInstallmentDate: DateTime.now().add(const Duration(days: 10)),
        deviceState: _deviceState,
      );

      if (_deviceState == DeviceState.locked) {
        enforceLock();
      } else {
        await NativeBridge.releaseLockScreen();
      }
    } catch (e) {
      _error = "Server ping failed";
      // If server ping fails, check offline lock trigger
      final isTriggered = await SessionManager.isOfflineLockTriggered();
      if (isTriggered) enforceLock();
    }

    _isLoading = false;
    _safeNotifyListeners();
  }

  /// Forcefully locks the device via NativeBridge and updates UI state.
  Future<void> enforceLock() async {
    if (_isDisposed) return;
    _deviceState = DeviceState.locked;
    _safeNotifyListeners(); // Instantly show overlay in Flutter

    final success = await NativeBridge.invokeLockScreen();
    if (_isDisposed) return;
    if (!success) {
      _error = 'Failed to invoke native lock screen. Check Admin privileges.';
      _safeNotifyListeners();
    }
  }

  /// Releases the lock and updates UI state.
  Future<void> releaseLock() async {
    if (_isDisposed) return;
    _deviceState = DeviceState.active;
    _safeNotifyListeners(); // Instantly remove overlay in Flutter

    await NativeBridge.releaseLockScreen();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _heartbeatTimer?.cancel();
    _fcmSubscription?.cancel();
    super.dispose();
  }
}
