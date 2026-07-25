import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';
import '../../features/bluetooth/data/datasources/bluetooth_datasource.dart';
import '../../features/attendance/presentation/providers/attendance_provider.dart';
import '../../core/services/storage_service.dart';

// Background task name
const String beaconScanTask = "beaconScanTask";

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    switch (task) {
      case beaconScanTask:
        await BackgroundBeaconService().scanAndNotify();
        break;
    }
    return Future.value(true);
  });
}

class BackgroundBeaconService {
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  final BluetoothDataSource _bluetoothDataSource = BluetoothDataSource();

  // These are nullable since they're set via initialize()
  AttendanceProvider? _attendanceProvider;
  StorageService? _storageService;

  // Cooldown to prevent multiple check-ins
  String? _lastProcessedBeaconId;
  DateTime? _lastProcessedTime;
  static const Duration processCooldown = Duration(minutes: 5);

  BackgroundBeaconService() {
    _initializeNotifications();
  }

  // Initialize with dependencies
  void initialize({
    required AttendanceProvider attendanceProvider,
    required StorageService storageService,
  }) {
    _attendanceProvider = attendanceProvider;
    _storageService = storageService;
    debugPrint('✅ BackgroundBeaconService initialized');
  }

  Future<void> _initializeNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings();
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );
  }

  void _onNotificationTap(NotificationResponse response) {
    final String? beaconId = response.payload;
    if (beaconId != null) {
      debugPrint("Beacon notification tapped: $beaconId");
      _handleManualCheckIn(beaconId);
    }
  }

  // Handle manual check-in from notification tap
  Future<void> _handleManualCheckIn(String beaconId) async {
    if (_attendanceProvider == null) {
      debugPrint('❌ AttendanceProvider not initialized');
      return;
    }

    try {
      if (_attendanceProvider!.isCheckedIn) {
        debugPrint('✅ Already checked in today');
        await _showNotification(
          'Already Checked In',
          'You have already checked in today',
          isError: true,
        );
        return;
      }

      await _showNotification(
        'Check-in Required',
        'Please open the app to complete your check-in with face and fingerprint',
        payload: beaconId,
      );
    } catch (e) {
      debugPrint('❌ Manual check-in error: $e');
    }
  }

  Future<void> scanAndNotify() async {
    try {
      debugPrint('🔍 Background beacon scan started');

      final isEnabled = await _bluetoothDataSource.isEnabled();
      if (!isEnabled) {
        debugPrint('⚠️ Bluetooth is not enabled');
        return;
      }

      if (_attendanceProvider != null && _attendanceProvider!.isCheckedIn) {
        debugPrint('✅ Already checked in today, skipping scan');
        return;
      }

      await _bluetoothDataSource.startScan(duration: const Duration(seconds: 10));

      StreamSubscription? subscription;
      subscription = _bluetoothDataSource.officeBeaconDetected.listen((beacon) async {
        final beaconId = _bluetoothDataSource.getBeaconId(beacon);
        debugPrint('📡 Background beacon detected: $beaconId');

        await _processBeaconForCheckIn(beaconId);

        subscription?.cancel();
        _bluetoothDataSource.stopScan();
      });

      await Future.delayed(const Duration(seconds: 15));
      await _bluetoothDataSource.stopScan();

    } catch (e) {
      debugPrint("❌ Background scan error: $e");
    }
  }

  // Process beacon for check-in
  Future<void> _processBeaconForCheckIn(String beaconId) async {
    try {
      // Check cooldown
      if (_lastProcessedBeaconId == beaconId && _lastProcessedTime != null) {
        final elapsed = DateTime.now().difference(_lastProcessedTime!);
        if (elapsed < processCooldown) {
          debugPrint('⏳ Cooldown active (${elapsed.inSeconds}s), skipping');
          return;
        }
      }

      if (_attendanceProvider == null) {
        debugPrint('❌ AttendanceProvider not available');
        await _showNotification(
          'Check-in Available',
          'Beacon detected! Open the app to check in.',
          payload: beaconId,
        );
        return;
      }

      if (_attendanceProvider!.isCheckedIn) {
        debugPrint('✅ Already checked in today');
        return;
      }

      // Check if auto check-in is enabled
      bool autoCheckInEnabled = true;
      if (_storageService != null) {
        autoCheckInEnabled = await _storageService!.getAutoCheckInEnabled() ?? true;
      }

      if (!autoCheckInEnabled) {
        debugPrint('ℹ️ Auto check-in disabled, showing notification only');
        await _showNotification(
          'Beacon Detected',
          'Tap to check in manually',
          payload: beaconId,
        );
        return;
      }

      // 🔥 CRITICAL: AUTO CHECK-IN WITH BIOMETRICS
      debugPrint('📸 Attempting auto check-in with biometrics...');

      _lastProcessedBeaconId = beaconId;
      _lastProcessedTime = DateTime.now();

      await _showNotification(
        'Processing Check-in',
        'Capturing biometrics... Please keep the app open.',
        payload: beaconId,
      );

      // ✅ STEP 1: Capture face photo
      debugPrint('📸 Capturing face for background check-in...');
      final facePhoto = await _attendanceProvider!.captureFacePhoto();
      if (facePhoto == null || facePhoto.isEmpty) {
        debugPrint('❌ Face capture failed for auto check-in');
        await _showNotification(
          'Check-in Failed',
          'Face capture failed. Please check in manually.',
          isError: true,
        );
        return;
      }
      debugPrint('✅ Face captured: ${facePhoto.length} bytes');

      // ✅ STEP 2: Get fingerprint data
      debugPrint('🔑 Getting fingerprint for background check-in...');
      String? fingerprintData = _attendanceProvider!.lastFingerprintData;

      if (fingerprintData == null || fingerprintData.isEmpty) {
        if (_storageService != null) {
          fingerprintData = await _storageService!.getStoredFingerprint();
        }
      }

      if (fingerprintData == null || fingerprintData.isEmpty) {
        debugPrint('❌ No fingerprint available for auto check-in');
        await _showNotification(
          'Fingerprint Required',
          'Please scan your fingerprint in the app to enable auto check-in.',
          isError: true,
        );
        return;
      }
      debugPrint('✅ Fingerprint available: ${fingerprintData.length} chars');

      // ✅ STEP 3: Send check-in
      debugPrint('📤 Sending auto check-in from background service...');
      debugPrint('  - beaconId: $beaconId');
      debugPrint('  - facePhoto length: ${facePhoto.length}');
      debugPrint('  - fingerprintData length: ${fingerprintData.length}');

      final result = await _attendanceProvider!.checkInWithBeacon(
        beaconId: beaconId,
        facePhotoBase64: facePhoto,
        fingerprintData: fingerprintData,
      );

      if (result['success'] == true) {
        debugPrint('✅ Auto check-in successful!');
        await _showNotification(
          '✅ Check-in Successful',
          'You have been automatically checked in at ${DateTime.now().toString().substring(11, 16)}',
        );
      } else {
        final error = result['error'] ?? 'Unknown error';
        debugPrint('❌ Auto check-in failed: $error');

        if (result['already_checked_in'] == true) {
          debugPrint('ℹ️ Already checked in today');
          await _showNotification(
            'Already Checked In',
            'You have already checked in today',
          );
        } else {
          await _showNotification(
            '❌ Check-in Failed',
            error,
            isError: true,
          );
        }
      }

    } catch (e) {
      debugPrint('❌ Process beacon error: $e');
      await _showNotification(
        'Check-in Error',
        'Failed to process check-in: ${e.toString()}',
        isError: true,
      );
    }
  }

  // Show notification
  Future<void> _showNotification(
    String title,
    String body, {
    String? payload,
    bool isError = false,
  }) async {
    try {
      final String channelId = isError ? 'error_channel' : 'beacon_channel';
      final String channelName = isError ? 'Error Notifications' : 'Beacon Detection';
      final String channelDescription = isError
          ? 'Shows check-in errors'
          : 'Detects office beacons for attendance';

      final int colorInt = isError ? 0xFFFF0000 : 0xFF0000FF; // Red or Blue

      final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: isError ? Importance.high : Importance.high,
        priority: isError ? Priority.high : Priority.high,
        ticker: 'ticker',
        color: Color(colorInt),
        styleInformation: const BigTextStyleInformation(''),
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

      final NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        id: DateTime.now().millisecondsSinceEpoch % 100000,
        title: title,
        body: body,
        payload: payload,
        notificationDetails: details,
      );
    } catch (e) {
      debugPrint('❌ Failed to show notification: $e');
    }
  }

  Future<void> scheduleBackgroundScan() async {
    await Workmanager().initialize(
      callbackDispatcher,
    );

    await Workmanager().registerPeriodicTask(
      "beacon_scan_periodic",
      beaconScanTask,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(
        networkType: NetworkType.connected,
        requiresBatteryNotLow: false,
      ),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
    );

    debugPrint('✅ Background beacon scan scheduled');
  }

  Future<void> stopBackgroundScan() async {
    await Workmanager().cancelAll();
    debugPrint('🛑 Background beacon scan stopped');
  }
}