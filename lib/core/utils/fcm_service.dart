import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Background message handler. Must be a top-level function.
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint("Handling a background message: ${message.messageId}");
  
  if (message.data['action'] == 'LOCK') {
    // If we are in the background, we need to save this state immediately
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('bg_lock_trigger', 'LOCKED');
    
    // We can also try invoking native bridge directly from here if Isolate allows it.
    // However, saving to SharedPreferences ensures the UI overlay reacts when brought to foreground.
  }
}

/// A global stream to broadcast FCM events to the providers.
final StreamController<String> fcmActionStreamController = StreamController<String>.broadcast();

/// Service handling Firebase Cloud Messaging (FCM).
class FcmService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint('User granted permission: ${settings.authorizationStatus}');

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    final token = await _firebaseMessaging.getToken();
    debugPrint('FCM Token: $token');

    // Handle incoming messages when the app is in the foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('FCM Foreground message received: ${message.data}');
      
      final action = message.data['action'];
      if (action != null) {
        // Broadcast the action (e.g., 'LOCK' or 'UNLOCK') to active providers
        fcmActionStreamController.add(action as String);
      }
    });

    // Handle clicks on notifications
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('FCM Notification Clicked!');
      final action = message.data['action'];
      if (action != null) {
        fcmActionStreamController.add(action as String);
      }
    });
  }
}
