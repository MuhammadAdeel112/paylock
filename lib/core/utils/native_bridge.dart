import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Production-ready NativeBridge to invoke Kotlin Device Administrator features.
class NativeBridge {
  static const MethodChannel _channel = MethodChannel('com.paylock.app/device');

  /// Invokes the native lock screen (DevicePolicyManager.lockNow).
  static Future<bool> invokeLockScreen() async {
    try {
      final bool result = await _channel.invokeMethod('lockDevice');
      return result;
    } on PlatformException catch (e) {
      debugPrint("Failed to invoke lock screen: '${e.message}'.");
      return false;
    }
  }

  /// Releases the lock screen (Placeholder for Native implementation).
  static Future<bool> releaseLockScreen() async {
    try {
      final bool result = await _channel.invokeMethod('unlockDevice');
      return result;
    } on PlatformException catch (e) {
      debugPrint("Failed to release lock screen: '${e.message}'.");
      return false;
    }
  }

  /// Blocks uninstallation of the app (Requires Device Admin active).
  static Future<bool> blockUninstallation() async {
    try {
      final bool result = await _channel.invokeMethod('blockUninstallation');
      return result;
    } on PlatformException catch (e) {
      debugPrint("Failed to block uninstallation: '${e.message}'.");
      return false;
    }
  }

  /// Disables Factory Reset from settings (Requires Device Admin / Profile Owner).
  static Future<bool> disableFactoryReset() async {
    try {
      final bool result = await _channel.invokeMethod('disableFactoryReset');
      return result;
    } on PlatformException catch (e) {
      debugPrint("Failed to disable factory reset: '${e.message}'.");
      return false;
    }
  }

  /// Checks whether the app has Device Administrator privileges.
  static Future<bool> checkAdminStatus() async {
    try {
      final bool result = await _channel.invokeMethod('checkAdminStatus');
      return result;
    } on PlatformException catch (e) {
      debugPrint("Failed to check admin status: '${e.message}'.");
      return false;
    }
  }
}
