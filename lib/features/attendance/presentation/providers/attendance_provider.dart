// lib/features/attendance/presentation/providers/attendance_provider.dart

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import '/../core/services/image_compression_service.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../domain/entities/attendance_entity.dart';

// ✅ Define TodayStatus class
class TodayStatus {
  final bool hasCheckedIn;
  final bool hasCheckedOut;
  final String? checkInTime;
  final String? checkOutTime;

  TodayStatus({
    required this.hasCheckedIn,
    required this.hasCheckedOut,
    this.checkInTime,
    this.checkOutTime,
  });
}

class AttendanceProvider extends ChangeNotifier {
  final AttendanceRepository _repository;

  bool _isLoading = false;
  bool _isCheckedIn = false;
  bool _isCheckedOut = false;
  String? _checkInTime;
  String? _checkOutTime;
  List<AttendanceEntity> _history = [];
  Map<String, dynamic> _stats = {};
  ScheduleEntity? _schedule;
  
  bool _isCheckingIn = false;
  bool _isCheckingOut = false;
  String? _errorMessage;
  String? _lastFacePhoto;
  String? _lastFingerprintData;

  int _pendingVerifications = 0;
  int _missedVerifications = 0;
  int _completedVerifications = 0;
  int _totalVerifications = 0;
  List<Map<String, dynamic>> _verificationDetails = [];

  AttendanceProvider(this._repository);

  // ============================================================
  // GETTERS
  // ============================================================
  bool get isLoading => _isLoading;
  bool get isCheckedIn => _isCheckedIn;
  bool get isCheckedOut => _isCheckedOut;
  String? get checkInTime => _checkInTime;
  String? get checkOutTime => _checkOutTime;
  List<AttendanceEntity> get history => _history;
  Map<String, dynamic> get stats => _stats;
  ScheduleEntity? get schedule => _schedule;
  bool get isCheckingIn => _isCheckingIn;
  bool get isCheckingOut => _isCheckingOut;
  String? get errorMessage => _errorMessage;
  String? get lastFacePhoto => _lastFacePhoto;
  String? get lastFingerprintData => _lastFingerprintData;

  int get pendingVerifications => _pendingVerifications;
  int get missedVerifications => _missedVerifications;
  int get completedVerifications => _completedVerifications;
  int get totalVerifications => _totalVerifications;
  List<Map<String, dynamic>> get verificationDetails => _verificationDetails;
  
  bool get hasVerificationIssues => _pendingVerifications > 0 || _missedVerifications > 0;
  bool get canCheckout => _isCheckedIn && !_isCheckedOut && !_isCheckingOut;

  // ============================================================
  // LOAD TODAY STATUS
  // ============================================================
  Future<void> loadTodayStatus() async {
    try {
      final result = await _repository.getTodayAttendance();
      _isCheckedIn = result.hasCheckedIn;
      _isCheckedOut = result.hasCheckedOut;
      _checkInTime = result.checkInTime;
      _checkOutTime = result.checkOutTime;
      
      await getVerificationStatus();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading today status: $e');
    }
  }

  // ============================================================
  // LOAD SCHEDULE
  // ============================================================
  Future<void> loadSchedule() async {
    try {
      _schedule = await _repository.getMySchedule();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading schedule: $e');
    }
  }

  // ============================================================
  // LOAD HISTORY - ✅ Added forceReload parameter
  // ============================================================
  Future<void> loadHistory({int days = 30, bool forceReload = false}) async {
    _isLoading = true;
    notifyListeners();
    try {
      // ✅ Clear history if force reload
      if (forceReload) {
        _history = [];
        notifyListeners();
      }
      _history = await _repository.getAttendanceHistory(days: days);
      debugPrint('✅ Loaded ${_history.length} history records');
    } catch (e) {
      debugPrint('Error loading history: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============================================================
  // LOAD DASHBOARD STATS
  // ============================================================
  Future<void> loadDashboardStats() async {
    try {
      final result = await _repository.getDashboardStats();
      if (result['success']) {
        _stats = result['stats'];
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading stats: $e');
    }
  }

  // ============================================================
  // ✅ REFRESH HISTORY - New method
  // ============================================================
  Future<void> refreshHistory({int days = 30}) async {
    await loadHistory(days: days, forceReload: true);
    await loadTodayStatus();
    await getVerificationStatus();
    notifyListeners();
  }

  // ============================================================
  // CHECK IN - ✅ Fixed to reload history
  // ============================================================
  Future<Map<String, dynamic>> checkIn({
    required String facePhotoBase64,
    required String fingerprintData,
  }) async {
    try {
      _isLoading = true;
      _lastFacePhoto = facePhotoBase64;
      _lastFingerprintData = fingerprintData;
      notifyListeners();

      String processedPhoto = facePhotoBase64;
      if (facePhotoBase64.length > 500000) {
        debugPrint('Compressing large image (${facePhotoBase64.length} bytes)');
        processedPhoto = await _compressBase64Image(facePhotoBase64);
      }

      final result = await _repository.checkIn(
        facePhotoBase64: processedPhoto,
        fingerprintData: fingerprintData,
      );

      if (result['success']) {
        // ✅ Reload all data after successful check-in
        await loadTodayStatus();
        await loadDashboardStats();
        await loadHistory(days: 30, forceReload: true);  // ✅ Force reload history
        await getVerificationStatus();
        debugPrint('✅ Check-in successful, data reloaded');
      } else {
        _errorMessage = result['error'];
      }

      return result;
    } catch (e) {
      _errorMessage = e.toString();
      return {'success': false, 'error': e.toString()};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============================================================
  // CHECK IN WITH BEACON - ✅ Fixed to reload history
  // ============================================================
  Future<Map<String, dynamic>> checkInWithBeacon({
    required String beaconId,
    required String facePhotoBase64,
    required String fingerprintData,
  }) async {
    if (_isCheckingIn) {
      return {'success': false, 'error': 'Already checking in'};
    }

    try {
      _isCheckingIn = true;
      _errorMessage = null;
      _lastFacePhoto = facePhotoBase64;
      _lastFingerprintData = fingerprintData;
      notifyListeners();

      String processedPhoto = facePhotoBase64;
      if (facePhotoBase64.length > 500000) {
        debugPrint('Compressing large image (${facePhotoBase64.length} bytes)');
        processedPhoto = await _compressBase64Image(facePhotoBase64);
      }

      final result = await _repository.checkInWithBeacon(
        beaconId: beaconId,
        facePhotoBase64: processedPhoto,
        fingerprintData: fingerprintData,
      );

      if (result['success']) {
        if (result['offline'] == true) {
          debugPrint('📴 Offline mode: Check-in saved locally');
          _errorMessage = 'Saved offline. Will sync when online.';
        } else {
          // ✅ Reload all data after successful check-in
          await loadTodayStatus();
          await loadDashboardStats();
          await loadHistory(days: 30, forceReload: true);  // ✅ Force reload history
          await getVerificationStatus();
          _isCheckedIn = true;
          debugPrint('✅ Beacon check-in successful, data reloaded');
        }
      } else {
        _errorMessage = result['error'];
      }

      return result;
    } catch (e) {
      _errorMessage = e.toString();
      return {'success': false, 'error': e.toString()};
    } finally {
      _isCheckingIn = false;
      notifyListeners();
      debugPrint('🔄 Check-in flag reset');
    }
  }

  // ============================================================
  // CHECKOUT - ✅ Fixed to reload history
  // ============================================================
  Future<Map<String, dynamic>> checkout({
    required String facePhotoBase64,
    required String fingerprintData,
    String? checkoutReason,
    bool emergencyOverride = false,
  }) async {
    if (_isCheckingOut) {
      return {'success': false, 'error': 'Already checking out'};
    }

    try {
      _isCheckingOut = true;
      _errorMessage = null;
      _lastFacePhoto = facePhotoBase64;
      _lastFingerprintData = fingerprintData;
      notifyListeners();

      String processedPhoto = facePhotoBase64;
      if (facePhotoBase64.length > 500000) {
        debugPrint('Compressing large image (${facePhotoBase64.length} bytes)');
        processedPhoto = await _compressBase64Image(facePhotoBase64);
      }

      final result = await _repository.checkOut(
        facePhotoBase64: processedPhoto,
        fingerprintData: fingerprintData,
        checkoutReason: checkoutReason,
        emergencyOverride: emergencyOverride,
      );

      if (result['success'] == true) {
        _isCheckedIn = false;
        _isCheckedOut = true;
        _checkOutTime = result['data']?['check_out_time'] ?? _getCurrentTime();
        
        final data = result['data'] ?? {};
        _pendingVerifications = data['pending_verifications'] ?? 0;
        _missedVerifications = data['missed_verifications'] ?? 0;
        _completedVerifications = data['random_verifications_completed'] ?? 0;
        _totalVerifications = data['random_verifications_total'] ?? 0;
        
        final hasIssues = _pendingVerifications > 0 || _missedVerifications > 0;
        
        if (hasIssues) {
          debugPrint('⚠️ Checkout with verification issues logged for HR');
          debugPrint('   Pending: $_pendingVerifications');
          debugPrint('   Missed: $_missedVerifications');
        }
        
        // ✅ Reload all data after successful checkout
        await loadDashboardStats();
        await loadHistory(days: 30, forceReload: true);  // ✅ Force reload history
        await getVerificationStatus();
        debugPrint('✅ Checkout successful, data reloaded');
        
        return {
          ...result,
          'has_verification_issues': hasIssues,
          'pending_verifications': _pendingVerifications,
          'missed_verifications': _missedVerifications,
        };
      } else {
        _errorMessage = result['error'];
        return result;
      }

    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('❌ Checkout error: $e');
      return {'success': false, 'error': e.toString()};
    } finally {
      _isCheckingOut = false;
      notifyListeners();
      debugPrint('🔄 Check-out flag reset');
    }
  }

  // ============================================================
  // CHECKOUT WITH STATUS
  // ============================================================
  Future<Map<String, dynamic>> checkoutWithStatus({
    required String facePhotoBase64,
    required String fingerprintData,
    String? checkoutReason,
    bool emergencyOverride = false,
  }) async {
    await getVerificationStatus();
    
    if (hasVerificationIssues) {
      debugPrint('⚠️ Verification issues detected but checkout will proceed');
    }
    
    return await checkout(
      facePhotoBase64: facePhotoBase64,
      fingerprintData: fingerprintData,
      checkoutReason: checkoutReason,
      emergencyOverride: emergencyOverride,
    );
  }

  // ============================================================
  // GET FULL TODAY STATUS
  // ============================================================
  Future<Map<String, dynamic>> getFullTodayStatus() async {
    try {
      final status = await _repository.getTodayAttendance();
      await getVerificationStatus();
      
      return {
        'hasCheckedIn': status.hasCheckedIn,
        'hasCheckedOut': status.hasCheckedOut,
        'checkInTime': status.checkInTime,
        'checkOutTime': status.checkOutTime,
        'pendingVerifications': _pendingVerifications,
        'missedVerifications': _missedVerifications,
        'completedVerifications': _completedVerifications,
        'totalVerifications': _totalVerifications,
        'hasVerificationIssues': hasVerificationIssues,
        'canCheckout': canCheckout,
      };
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // ============================================================
  // GET VERIFICATION STATUS
  // ============================================================
  Future<Map<String, dynamic>> getVerificationStatus() async {
    try {
      final result = await _repository.getVerificationStatus();
      
      if (result['success'] == true) {
        final status = result['status'] ?? {};
        final verifications = status['random_verifications'] ?? {};
        
        _pendingVerifications = verifications['pending'] ?? 0;
        _missedVerifications = verifications['missed'] ?? 0;
        _completedVerifications = verifications['completed'] ?? 0;
        _totalVerifications = verifications['total_required'] ?? 0;
        _verificationDetails = List<Map<String, dynamic>>.from(
          status['verification_details'] ?? []
        );
        notifyListeners();
        
        return {
          'success': true,
          'pending': _pendingVerifications,
          'missed': _missedVerifications,
          'completed': _completedVerifications,
          'total': _totalVerifications,
          'details': _verificationDetails,
        };
      }
      
      return {
        'success': false,
        'pending': 0,
        'missed': 0,
        'completed': 0,
        'total': 0,
      };
      
    } catch (e) {
      debugPrint('Error loading verification status: $e');
      return {
        'success': false,
        'error': e.toString(),
        'pending': 0,
        'missed': 0,
        'completed': 0,
        'total': 0,
      };
    }
  }

  // ============================================================
  // CHECK RANDOM VERIFICATION
  // ============================================================
  Future<Map<String, dynamic>> checkRandomVerification() async {
    try {
      final result = await _repository.checkRandomVerification();
      return result;
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
        'needs_verification': false,
      };
    }
  }

  // ============================================================
  // SUBMIT VERIFICATION
  // ============================================================
  Future<Map<String, dynamic>> submitVerification({
    required int verificationId,
    required String verificationType,
    String? facePhoto,
    String? fingerprintData,
  }) async {
    try {
      debugPrint('🔄 Submitting verification...');
      
      final result = await _repository.submitVerification(
        verificationId: verificationId,
        verificationType: verificationType,
        facePhoto: facePhoto,
        fingerprintData: fingerprintData,
      );
      
      debugPrint('✅ Verification result: ${result['success']}');
      
      if (result['success'] == true) {
        await getVerificationStatus();
        await loadHistory(days: 30, forceReload: true);  // ✅ Reload history after verification
        return result;
      }
      
      return result;
    } catch (e) {
      debugPrint('❌ Submit verification error: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // ============================================================
  // CAPTURE FACE PHOTO
  // ============================================================
  Future<String?> captureFacePhoto() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 70,
      );
      
      if (image == null) return null;
      
      final File imageFile = File(image.path);
      
      final compressedBytes = await _compressImage(imageFile);
      
      final base64Image = base64Encode(compressedBytes);
      final fullBase64 = "data:image/jpeg;base64,$base64Image";
      
      _lastFacePhoto = fullBase64;
      return fullBase64;
    } catch (e) {
      _errorMessage = "Failed to capture face photo: $e";
      return null;
    }
  }

  // ============================================================
  // SET FINGERPRINT DATA
  // ============================================================
  void setFingerprintData(String data) {
    _lastFingerprintData = data;
    notifyListeners();
  }
  
  void clearBiometricData() {
    _lastFacePhoto = null;
    _lastFingerprintData = null;
    notifyListeners();
  }

  // ============================================================
  // REFRESH
  // ============================================================
  Future<void> refresh() async {
    await Future.wait([
      loadTodayStatus(),
      loadSchedule(),
      loadDashboardStats(),
      loadHistory(days: 30, forceReload: true),
      getVerificationStatus(),
    ]);
  }

  // ============================================================
  // HELPERS
  // ============================================================
  Future<Uint8List> _compressImage(File imageFile) async {
    try {
      final result = await FlutterImageCompress.compressWithFile(
        imageFile.absolute.path,
        minWidth: 600,
        minHeight: 600,
        quality: 70,
      );
      return result ?? await imageFile.readAsBytes();
    } catch (e) {
      debugPrint('Compression error: $e');
      return await imageFile.readAsBytes();
    }
  }

  Future<String> _compressBase64Image(String base64String) async {
    try {
      String rawBase64 = base64String;
      if (base64String.contains(',')) {
        rawBase64 = base64String.split(',').last;
      }
      
      final bytes = base64Decode(rawBase64);
      final compressedBytes = await ImageCompressionService.compressBytes(bytes);
      final compressedBase64 = base64Encode(compressedBytes);
      
      if (base64String.contains(',')) {
        final prefix = base64String.split(',').first;
        return '$prefix,$compressedBase64';
      }
      
      return compressedBase64;
    } catch (e) {
      debugPrint('Base64 compression failed: $e');
      return base64String;
    }
  }

  String _getCurrentTime() {
    final now = DateTime.now();
    final hour = now.hour;
    final minute = now.minute;
    final ampm = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $ampm';
  }
}