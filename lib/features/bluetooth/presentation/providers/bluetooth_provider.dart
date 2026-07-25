// lib/features/bluetooth/presentation/providers/bluetooth_provider.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../data/datasources/bluetooth_datasource.dart';
import '../../../attendance/presentation/providers/attendance_provider.dart';
import '../../domain/repositories/bluetooth_repository.dart';

class BluetoothProvider extends ChangeNotifier {
  static const String esp32Uuid = "E2C56DB5-DFFB-48D2-B060-D0F5A71096E0";
  static const String esp32Name = "Office Beacon 001";
  
  final BluetoothDataSource _bluetoothDataSource;
  AttendanceProvider? _attendanceProvider;
  final BluetoothRepository? _bluetoothRepository;
  
  bool _isScanning = false;
  String? _detectedBeacon;
  bool _isAutoCheckInEnabled = true;
  String? _errorMessage;
  bool _isDisposed = false;
  bool _isDialogShowing = false; // ✅ ADD THIS
  
  StreamSubscription? _beaconSubscription;
  BuildContext? _context;

  BluetoothProvider(
    this._bluetoothDataSource, 
    [this._attendanceProvider, 
    this._bluetoothRepository]
  ) {
    debugPrint('📌 BluetoothProvider Constructor:');
    debugPrint('  - _attendanceProvider: ${_attendanceProvider != null ? '✅ EXISTS' : '❌ NULL'}');
    debugPrint('  - _bluetoothRepository: ${_bluetoothRepository != null ? '✅ EXISTS' : '❌ NULL'}');
  }
  
  bool get isScanning => _isScanning;
  String? get detectedBeacon => _detectedBeacon;
  bool get isAutoCheckInEnabled => _isAutoCheckInEnabled;
  String? get errorMessage => _errorMessage;
  
  bool get isProcessingCheckIn => _attendanceProvider?.isCheckingIn ?? false;
  
  void setContext(BuildContext context) {
    _context = context;
    debugPrint('✅ Context set in BluetoothProvider');
  }
  
  void toggleAutoCheckIn() {
    if (_isDisposed) return;
    _isAutoCheckInEnabled = !_isAutoCheckInEnabled;
    _safeNotifyListeners();
  }
  
  void setAttendanceProvider(AttendanceProvider provider) {
    _attendanceProvider = provider;
    debugPrint('✅ AttendanceProvider manually set');
  }
  
  Future<void> fetchAllowedBeacons() async {
    if (_isDisposed) return;
    
    try {
      List<String> beaconIds = [];
      
      if (_bluetoothRepository != null) {
        final beacons = await _bluetoothRepository?.getOfficeBeacons() ?? [];
        beaconIds = beacons.map((b) => b.id).toList();
        
        if (!beaconIds.contains(esp32Uuid)) {
          beaconIds.add(esp32Uuid);
          debugPrint('✅ Added ESP32 beacon to allowed list');
        }
        
        debugPrint('✅ Loaded ${beaconIds.length} beacons from API');
      } else {
        beaconIds = [esp32Uuid];
        debugPrint('✅ Using ESP32 beacon as default');
      }
      
      _bluetoothDataSource.updateAllowedBeacons(beaconIds);
      _safeNotifyListeners();
    } catch (e) {
      _errorMessage = "Failed to fetch beacons: $e";
      debugPrint('❌ $_errorMessage');
      _bluetoothDataSource.updateAllowedBeacons([esp32Uuid]);
    }
  }
  
  Future<void> testManualCheckIn(BuildContext context) async {
    debugPrint('🧪 Manual test check-in triggered!');
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Manual check-in triggered!'),
        backgroundColor: Colors.blue,
      ),
    );
    
    if (_attendanceProvider != null && !_attendanceProvider!.isCheckedIn) {
      debugPrint('✅ Manual: AttendanceProvider is available and not checked in');
      await _handleAutoCheckIn(esp32Uuid, context);
    } else {
      debugPrint('⚠️ Manual: Cannot check in. AttendanceProvider: $_attendanceProvider, isCheckedIn: ${_attendanceProvider?.isCheckedIn}');
    }
  }
  
  Future<void> startScanning(BuildContext context) async {
    if (_isScanning || _isDisposed) return;
    
    _context = context;
    
    if (await Permission.location.isDenied) {
      final status = await Permission.location.request();
      if (status.isDenied) {
        _errorMessage = "Location permission required for Bluetooth scanning";
        debugPrint(_errorMessage);
        return;
      }
    }
    
    if (await Permission.bluetoothScan.isDenied) {
      final status = await Permission.bluetoothScan.request();
      if (status.isDenied) {
        _errorMessage = "Bluetooth scan permission required";
        debugPrint(_errorMessage);
        return;
      }
    }
    
    bool isEnabled = false;
    for (int i = 0; i < 3; i++) {
      isEnabled = await _bluetoothDataSource.isEnabled();
      if (isEnabled) break;
      await Future.delayed(const Duration(seconds: 1));
    }
    
    if (!isEnabled) {
      _errorMessage = "Bluetooth is not enabled";
      debugPrint(_errorMessage);
      return;
    }
    
    _isScanning = true;
    _errorMessage = null;
    _safeNotifyListeners();
    
    await _beaconSubscription?.cancel();
    
    debugPrint('📌 AttendanceProvider status: ${_attendanceProvider != null ? '✅ AVAILABLE' : '❌ NULL'}');
    if (_attendanceProvider != null) {
      debugPrint('📌 isCheckedIn: ${_attendanceProvider!.isCheckedIn}');
      debugPrint('📌 isCheckingIn: ${_attendanceProvider!.isCheckingIn}');
      debugPrint('📌 isAutoCheckInEnabled: $_isAutoCheckInEnabled');
    }
    
    _beaconSubscription = _bluetoothDataSource.officeBeaconDetected.listen(
      (beacon) async {
        if (_isDisposed) return;
        
        if (_context == null || !_context!.mounted) {
          debugPrint('❌ Context is null or not mounted, skipping auto check-in');
          return;
        }
        
        final beaconId = _bluetoothDataSource.getBeaconId(beacon);
        final beaconName = beacon.device.platformName;
        final rssi = beacon.rssi;
        
        debugPrint('📡 Detected: "$beaconName" (RSSI: $rssi, ID: $beaconId)');
        
        if (beaconId == esp32Uuid || 
            beaconName.contains(esp32Name) || 
            beaconName.contains("Office")) {
          debugPrint('🟢 ESP32 Beacon detected: $beaconName');
          _detectedBeacon = beaconId;
          _safeNotifyListeners();
          
          final bool isProcessing = _attendanceProvider?.isCheckingIn ?? false;
          final bool isCheckedIn = _attendanceProvider?.isCheckedIn ?? false;
          
          debugPrint('📌 Auto check-in conditions check:');
          debugPrint('  - isAutoCheckInEnabled: $_isAutoCheckInEnabled');
          debugPrint('  - attendanceProvider: ${_attendanceProvider != null ? '✅' : '❌'}');
          debugPrint('  - isProcessingCheckIn: $isProcessing');
          debugPrint('  - isCheckedIn: $isCheckedIn');
          
          if (_attendanceProvider != null && 
              _isAutoCheckInEnabled && 
              !isProcessing &&
              !isCheckedIn) {
            debugPrint('✅ ALL CONDITIONS MET! Triggering auto check-in...');
            await _handleAutoCheckIn(beaconId, _context!);
          } else {
            debugPrint('⚠️ Auto check-in conditions NOT MET');
          }
        }
      },
      onError: (error) {
        debugPrint('❌ Stream error: $error');
      },
    );
    
    await _bluetoothDataSource.startScan(duration: const Duration(seconds: 35));
    
    Future.delayed(const Duration(seconds: 37), () {
      if (_isScanning) {
        _bluetoothDataSource.stopScan();
        _isScanning = false;
        _safeNotifyListeners();
        debugPrint('⏹️ Scan stopped after timeout');
      }
    });
  }
  
  Future<void> _handleAutoCheckIn(String beaconId, BuildContext context) async {
    if (!context.mounted) {
      debugPrint('❌ Context is not mounted, cannot handle auto check-in');
      return;
    }
    
    if ((_attendanceProvider?.isCheckingIn ?? false) || _isDisposed) {
      debugPrint('⚠️ Already checking in or disposed');
      return;
    }
    
    debugPrint("🔔 Beacon detected: $beaconId - attempting auto check-in");
    await _showBiometricVerificationDialog(beaconId, context);
  }
  
  // ✅ FIXED: Added lock to prevent multiple dialogs
  Future<void> _showBiometricVerificationDialog(String beaconId, BuildContext context) async {
    // ✅ CHECK LOCK
    if (_isDialogShowing) {
      debugPrint('⚠️ Dialog already showing, skipping...');
      return;
    }
    
    if (_isDisposed) {
      debugPrint('❌ Provider disposed');
      return;
    }
    
    if (!context.mounted) {
      debugPrint('❌ Context is not mounted, cannot show dialog');
      return;
    }

    // ✅ SET LOCK
    _isDialogShowing = true;
    debugPrint('🔒 Dialog lock acquired');

    try {
      final result = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.location_on, color: Colors.green),
              SizedBox(width: 8),
              Text('Office Beacon Detected'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.fingerprint, size: 50, color: Colors.blue),
              const SizedBox(height: 16),
              const Text(
                'You are near an office beacon.',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                'Beacon ID: $beaconId',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              const Text(
                'Please verify your identity to check in.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (dialogContext.mounted) Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                if (dialogContext.mounted) Navigator.pop(dialogContext, true);
              },
              icon: const Icon(Icons.fingerprint),
              label: const Text('Verify'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );

      debugPrint('🔓 Dialog result: $result');

      if (result == true && _attendanceProvider != null && !_isDisposed) {
        debugPrint('✅ User verified, proceeding to biometric verification');
        await _navigateToBiometricVerification(beaconId, context);
      } else {
        debugPrint('⚠️ User cancelled or attendance provider not available');
      }
    } finally {
      // ✅ RELEASE LOCK
      _isDialogShowing = false;
      debugPrint('🔓 Dialog lock released');
    }
  }
  
  Future<void> _navigateToBiometricVerification(String beaconId, BuildContext context) async {
    debugPrint('🔍 _navigateToBiometricVerification STARTED');
    
    if (_isDisposed) {
      debugPrint('❌ Provider disposed');
      return;
    }
    
    if (!context.mounted) {
      debugPrint('❌ Context not mounted');
      return;
    }
    
    try {
      // Step 1: Selfie
      debugPrint('📸 Pushing Selfie screen...');
      final faceResult = await context.push(
        '/selfie',
        extra: {
          'purpose': 'auto_check_in',
          'beacon_id': beaconId,
        },
      );
      
      debugPrint('📸 Face result: ${faceResult != null ? "✅ Received" : "❌ Null"}');
      
      if (faceResult == null) {
        debugPrint('⚠️ Face verification cancelled');
        return;
      }
      
      if (_isDisposed || !context.mounted) {
        debugPrint('❌ Lost context after selfie');
        return;
      }
      
      String facePhotoBase64;
      if (faceResult is Map) {
        facePhotoBase64 = faceResult['image'] ?? faceResult.toString();
      } else {
        facePhotoBase64 = faceResult.toString();
      }
      
      debugPrint('📸 Face photo size: ${facePhotoBase64.length} chars');
      
      // Step 2: Fingerprint
      debugPrint('🖐️ Pushing Fingerprint screen...');
      final fingerprintResult = await context.push(
        '/fingerprint',
        extra: {'purpose': 'auto_check_in'},
      );
      
      debugPrint('🖐️ Fingerprint result: ${fingerprintResult != null ? "✅ Received" : "❌ Null"}');
      
      if (fingerprintResult == null) {
        debugPrint('⚠️ Fingerprint verification cancelled');
        return;
      }
      
      if (_isDisposed || !context.mounted) {
        debugPrint('❌ Lost context after fingerprint');
        return;
      }
      
      // Step 3: Call Check-in API
      debugPrint('📤 Calling check-in API...');
      final result = await _attendanceProvider!.checkInWithBeacon(
        beaconId: beaconId,
        facePhotoBase64: facePhotoBase64,
        fingerprintData: fingerprintResult.toString(),
      );
      
      debugPrint('📤 Check-in result: $result');
      
      if (!context.mounted) {
        debugPrint('❌ Context lost after API call');
        return;
      }
      
      _showCheckInResultDialog(result, context);
      
    } catch (e) {
      debugPrint('❌ Error in _navigateToBiometricVerification: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
  
  void _showCheckInResultDialog(Map<String, dynamic> result, BuildContext context) {
    if (_isDisposed) return;
    if (!context.mounted) return;
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Icon(
          result['success'] ? Icons.check_circle : Icons.error,
          color: result['success'] ? Colors.green : Colors.red,
          size: 48,
        ),
        content: Text(result['success'] 
          ? 'Auto check-in successful!\n${result['message'] ?? ""}' 
          : 'Check-in failed: ${result['error']}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
  
  Future<void> stopScanning() async {
    if (!_isScanning || _isDisposed) return;
    
    await _beaconSubscription?.cancel();
    _beaconSubscription = null;
    
    await _bluetoothDataSource.stopScan();
    _isScanning = false;
    _detectedBeacon = null;
    _safeNotifyListeners();
  }
  
  void clearDetectedBeacon() {
    if (_isDisposed) return;
    _detectedBeacon = null;
    _safeNotifyListeners();
  }
  
  void clearError() {
    if (_isDisposed) return;
    _errorMessage = null;
    _safeNotifyListeners();
  }
  
  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }
  
  @override
  void dispose() {
    _isDisposed = true;
    _beaconSubscription?.cancel();
    stopScanning();
    super.dispose();
  }
}