import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationHelper {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  
  static Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings();
    
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    
    // ✅ FIXED: settings is now a named parameter
    await _notifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );
  }
  
  static void _onNotificationTap(NotificationResponse response) {
    final String? beaconId = response.payload;
    if (beaconId != null && response.actionId == 'check_in') {
      debugPrint("Check-in with beacon: $beaconId");
    }
  }
  
  static Future<void> showBeaconNotification(String beaconId) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'beacon_channel',
      'Beacon Detection',
      channelDescription: 'Detects office beacons for attendance',
      importance: Importance.high,
      priority: Priority.high,
    );
    
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();
    
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    // ✅ FIXED: Changed 'details' to 'notificationDetails'
    await _notifications.show(
      id: DateTime.now().millisecondsSinceEpoch.hashCode,
      title: 'Office Beacon Detected',
      body: 'You are near an office beacon. Tap to check in.',
      payload: beaconId,
      notificationDetails: details,
    );
  }
  
  static Future<void> showCheckInSuccessNotification() async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'attendance_channel',
      'Attendance',
      channelDescription: 'Attendance notifications',
      importance: Importance.defaultImportance,
    );
    
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();
    
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    // ✅ FIXED: Changed 'details' to 'notificationDetails'
    await _notifications.show(
      id: DateTime.now().millisecondsSinceEpoch.hashCode,
      title: 'Check-in Successful',
      body: 'You have been checked in successfully.',
      notificationDetails: details,
    );
  }
}