import 'package:shared_preferences/shared_preferences.dart';

/// Local storage session manager handling Auth and Heartbeat tracking.
class SessionManager {
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyToken = 'auth_token';
  static const String _keyLastPing = 'last_ping_timestamp';

  /// Saves the login state and auth token.
  static Future<void> saveLoginSession(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyToken, token);
    await updateLastPingTime(); // Initialize heartbeat
  }

  /// Clears the login session and heartbeat.
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyIsLoggedIn);
    await prefs.remove(_keyToken);
    await prefs.remove(_keyLastPing);
  }

  /// Checks if the user is currently logged in.
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  /// Retrieves the auth token.
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  /// Updates the timestamp for offline timer (Heartbeat) tracking.
  static Future<void> updateLastPingTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyLastPing, DateTime.now().millisecondsSinceEpoch);
  }

  /// Gets the last successful ping timestamp.
  static Future<DateTime?> getLastPingTime() async {
    final prefs = await SharedPreferences.getInstance();
    final millis = prefs.getInt(_keyLastPing);
    if (millis != null) {
      return DateTime.fromMillisecondsSinceEpoch(millis);
    }
    return null;
  }

  /// Checks if 24 hours have passed since the last ping (Offline Lock Logic).
  static Future<bool> isOfflineLockTriggered() async {
    final lastPing = await getLastPingTime();
    if (lastPing == null) return false; // Never pinged, ignore or enforce depending on policy.
    
    final difference = DateTime.now().difference(lastPing);
    return difference.inHours >= 24;
  }
}
