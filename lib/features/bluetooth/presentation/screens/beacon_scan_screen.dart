// lib/features/bluetooth/presentation/screens/beacon_scan_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../providers/bluetooth_provider.dart';
import '../../../attendance/presentation/providers/attendance_provider.dart';
import '../../../verification/selfie/screens/selfie_screen.dart';
import '../../../verification/fingerprint/screens/fingerprint_screen.dart';

class BeaconScanScreen extends StatefulWidget {
  const BeaconScanScreen({super.key});

  @override
  State<BeaconScanScreen> createState() => _BeaconScanScreenState();
}

class _BeaconScanScreenState extends State<BeaconScanScreen> {
  bool _isProcessingCheckIn = false;
  Timer? _dialogTimeoutTimer;
  bool _isDialogShowing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<BluetoothProvider>();
      provider.startScanning(context);
    });
  }

  @override
  void dispose() {
    _dialogTimeoutTimer?.cancel();
    context.read<BluetoothProvider>().stopScanning();
    super.dispose();
  }

  void _resetCheckInLock() {
    if (_isProcessingCheckIn) {
      debugPrint('🔄 Manually resetting check-in lock');
      _isProcessingCheckIn = false;
      _dialogTimeoutTimer?.cancel();
      _isDialogShowing = false;
      if (mounted) setState(() {});
    }
  }

  void onBeaconDetected(String beaconId, String beaconName) async {
    final attendanceProvider = context.read<AttendanceProvider>();

    if (_isProcessingCheckIn) {
      debugPrint('⏳ Already processing, skipping...');
      return;
    }

    if (attendanceProvider.isCheckedIn) {
      debugPrint('✅ Already checked in, skipping...');
      return;
    }

    if (_isDialogShowing) {
      debugPrint('⚠️ Dialog already showing, skipping...');
      return;
    }

    _isProcessingCheckIn = true;
    _isDialogShowing = true;
    if (mounted) setState(() {});
    debugPrint('🔒 Dialog lock acquired for beacon: $beaconName');

    try {
      final shouldProceed = await _showCheckInDialogWithTimeout(beaconName);
      
      _isDialogShowing = false;
      
      if (shouldProceed == true) {
        await Future.delayed(const Duration(milliseconds: 150));
        await _startBiometricVerification();
      } else {
        debugPrint('❌ User cancelled or dialog timed out');
      }
    } catch (e) {
      debugPrint('❌ Error during check-in flow: $e');
      _isDialogShowing = false;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Check-in error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      _isProcessingCheckIn = false;
      _isDialogShowing = false;
      _dialogTimeoutTimer?.cancel();
      if (mounted) setState(() {});
      debugPrint('🔓 Dialog lock released');
    }
  }

  Future<bool?> _showCheckInDialogWithTimeout(String beaconName) async {
    final completer = Completer<bool?>();
    
    _dialogTimeoutTimer = Timer(const Duration(seconds: 15), () {
      if (!completer.isCompleted) {
        debugPrint('⏰ Dialog timed out');
        completer.complete(false);
        _isDialogShowing = false;
        if (mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        }
      }
    });

    if (!mounted) {
      completer.complete(false);
      return completer.future;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.bluetooth_rounded, color: Colors.blue, size: 28),
            SizedBox(width: 12),
            Text(
              'Check-in Detected',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          'Do you want to check in at "$beaconName"?',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _dialogTimeoutTimer?.cancel();
              _isDialogShowing = false;
              Navigator.pop(dialogContext, false);
              if (!completer.isCompleted) completer.complete(false);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _dialogTimeoutTimer?.cancel();
              _isDialogShowing = false;
              Navigator.pop(dialogContext, true);
              if (!completer.isCompleted) completer.complete(true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Check In'),
          ),
        ],
      ),
    ).then((_) {
      _isDialogShowing = false;
      if (!completer.isCompleted) {
        completer.complete(false);
      }
    });

    return completer.future;
  }

  Future<void> _startBiometricVerification() async {
    try {
      final facePhoto = await _captureFacePhoto();
      if (facePhoto == null) {
        debugPrint('❌ Face capture cancelled');
        return;
      }

      debugPrint('🖐️ Pushing Fingerprint screen...');
      final fingerprintData = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const FingerprintScreen(purpose: 'check_in'),
        ),
      );

      if (fingerprintData == null) {
        debugPrint('❌ Fingerprint verification cancelled');
        return;
      }

      debugPrint('✅ Fingerprint data received: ${fingerprintData.length} chars');

      await _submitCheckIn(facePhoto, fingerprintData);

    } catch (e) {
      debugPrint('❌ Biometric verification error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Verification failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<String?> _captureFacePhoto() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SelfieScreen(purpose: 'check_in'),
      ),
    );
    
    if (result is Map) {
      return result['image'] as String?;
    }
    return result as String?;
  }

  Future<void> _submitCheckIn(String facePhoto, String fingerprintData) async {
    final provider = context.read<AttendanceProvider>();

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    try {
      final result = await provider.checkIn(
        facePhotoBase64: facePhoto,
        fingerprintData: fingerprintData,
      );

      if (mounted) {
        Navigator.pop(context);
      }

      if (result['success']) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Check-in successful!'),
              backgroundColor: Colors.green,
            ),
          );
          await provider.loadTodayStatus();
          await provider.getVerificationStatus();
          if (mounted) setState(() {});
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Check-in failed: ${result['error'] ?? 'Unknown error'}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _testManualCheckIn() {
    if (!_isProcessingCheckIn && !_isDialogShowing) {
      onBeaconDetected('10a7f5d0-60b0-d248-fbdf-b56dc5e20001', 'Office Beacon 001');
    }
  }

  // ============================================================
  // BUILD METHOD - REMOVED SCAFFOLD
  // ============================================================
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BluetoothProvider>();
    final attendanceProvider = context.watch<AttendanceProvider>();
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      color: Colors.grey.shade50,
      child: provider.isScanning
          ? Column(
              children: [
                LinearProgressIndicator(
                  backgroundColor: Colors.grey.shade200,
                  color: primaryColor,
                  minHeight: 3,
                ),
                Expanded(
                  child: provider.detectedBeacon == null
                      ? _buildScanningUI(theme, primaryColor, screenHeight, screenWidth, attendanceProvider)
                      : _buildDetectedBeacon(
                          provider, 
                          primaryColor, 
                          screenWidth, 
                          screenHeight,
                          attendanceProvider,
                        ),
                ),
                SizedBox(height: bottomPadding),
              ],
            )
          : _buildBluetoothOffUI(theme, primaryColor, provider, screenHeight, screenWidth),
    );
  }

  Widget _buildScanningUI(
    ThemeData theme,
    Color primaryColor,
    double screenHeight,
    double screenWidth,
    AttendanceProvider attendanceProvider,
  ) {
    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.06,
          vertical: screenHeight * 0.04,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: screenWidth * 0.28,
              width: screenWidth * 0.28,
              constraints: const BoxConstraints(
                minHeight: 80,
                minWidth: 80,
                maxHeight: 120,
                maxWidth: 120,
              ),
              decoration: BoxDecoration(
                color: primaryColor.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(
                attendanceProvider.isCheckedIn ? Icons.check_circle : Icons.bluetooth_searching,
                size: screenWidth * 0.14,
                color: attendanceProvider.isCheckedIn ? Colors.green : Colors.blue,
              ),
            ),
            
            SizedBox(height: screenHeight * 0.03),
            
            Text(
              attendanceProvider.isCheckedIn ? 'Already Checked In ✅' : 'Scanning for Beacons',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: screenWidth * 0.06,
              ),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: screenHeight * 0.015),
            
            Text(
              attendanceProvider.isCheckedIn
                  ? 'You are checked in at ${attendanceProvider.checkInTime ?? "N/A"}'
                  : 'Looking for nearby company beacons...',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            
            const SizedBox(height: 8),
            
            if (!attendanceProvider.isCheckedIn)
              const Text(
                'Make sure Bluetooth is enabled',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            
            SizedBox(height: screenHeight * 0.04),
            
            if (!attendanceProvider.isCheckedIn)
              const CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetectedBeacon(
    BluetoothProvider provider,
    Color primaryColor,
    double screenWidth,
    double screenHeight,
    AttendanceProvider attendanceProvider,
  ) {
    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.06,
          vertical: screenHeight * 0.04,
        ),
        child: Card(
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.06,
              vertical: screenHeight * 0.035,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  attendanceProvider.isCheckedIn ? Icons.check_circle : Icons.wifi,
                  size: screenWidth * 0.2,
                  color: attendanceProvider.isCheckedIn ? Colors.green : Colors.blue,
                ),
                
                SizedBox(height: screenHeight * 0.02),
                
                Text(
                  attendanceProvider.isCheckedIn ? 'Already Checked In ✅' : 'Beacon Detected!',
                  style: TextStyle(
                    fontSize: screenWidth * 0.06,
                    fontWeight: FontWeight.bold,
                    color: attendanceProvider.isCheckedIn ? Colors.green.shade700 : Colors.blue.shade700,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                SizedBox(height: screenHeight * 0.01),
                
                Flexible(
                  child: Text(
                    'ID: ${provider.detectedBeacon}',
                    style: TextStyle(
                      fontSize: screenWidth * 0.035,
                      color: Colors.grey.shade600,
                      fontFamily: 'monospace',
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
                
                SizedBox(height: screenHeight * 0.015),
                
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: attendanceProvider.isCheckedIn 
                        ? Colors.green.shade50 
                        : Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info,
                        color: attendanceProvider.isCheckedIn 
                            ? Colors.green 
                            : Colors.blue, 
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          attendanceProvider.isCheckedIn
                              ? 'You are already checked in.'
                              : 'Auto check-in will trigger when you approach the beacon.',
                          style: const TextStyle(fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 3,
                        ),
                      ),
                    ],
                  ),
                ),
                
                SizedBox(height: screenHeight * 0.02),
                
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: attendanceProvider.isCheckedIn || _isProcessingCheckIn || _isDialogShowing
                            ? null 
                            : _testManualCheckIn,
                        icon: const Icon(Icons.play_arrow, size: 18),
                        label: const Text('Test Check-in'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: attendanceProvider.isCheckedIn || _isProcessingCheckIn 
                              ? Colors.grey 
                              : Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => provider.clearDetectedBeacon(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: Colors.grey),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text('Scan Again'),
                      ),
                    ),
                  ],
                ),
                
                if (_isProcessingCheckIn) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.orange,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Processing check-in...',
                          style: TextStyle(color: Colors.orange),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBluetoothOffUI(
    ThemeData theme,
    Color primaryColor,
    BluetoothProvider provider,
    double screenHeight,
    double screenWidth,
  ) {
    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.06,
          vertical: screenHeight * 0.04,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: screenWidth * 0.32,
              width: screenWidth * 0.32,
              constraints: const BoxConstraints(
                minHeight: 100,
                minWidth: 100,
                maxHeight: 140,
                maxWidth: 140,
              ),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.bluetooth_disabled,
                size: screenWidth * 0.16,
                color: Colors.red,
              ),
            ),
            
            SizedBox(height: screenHeight * 0.03),
            
            Text(
              'Bluetooth Disabled',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: screenWidth * 0.06,
              ),
              textAlign: TextAlign.center,
            ),
            
            SizedBox(height: screenHeight * 0.015),
            
            const Text(
              'Please enable Bluetooth to scan for beacons',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            
            SizedBox(height: screenHeight * 0.04),
            
            SizedBox(
              width: screenWidth * 0.7,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await provider.startScanning(context);
                },
                icon: const Icon(Icons.bluetooth),
                label: const Text('Enable & Scan'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}