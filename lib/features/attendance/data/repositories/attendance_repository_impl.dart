// lib/features/attendance/data/repositories/attendance_repository_impl.dart
import 'package:flutter/foundation.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_remote_datasource.dart';
import '../../../../core/database/database_helper.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceRemoteDataSource _remoteDataSource;
  final DatabaseHelper _db = DatabaseHelper();

  AttendanceRepositoryImpl(this._remoteDataSource);

  // ============================================================
  // CHECK-IN
  // ============================================================
  @override
  Future<Map<String, dynamic>> checkIn({
    required String facePhotoBase64,
    required String fingerprintData,
  }) async {
    try {
      debugPrint('📤 Repository: checkIn called');
      final response = await _remoteDataSource.checkIn({
        'face_photo': facePhotoBase64,
        'fingerprint_data': fingerprintData,
      });
      debugPrint('📥 Repository: checkIn response: $response');
      return response;
    } catch (e) {
      debugPrint('❌ Network error, saving check-in offline: $e');
      
      try {
        await _db.insertPendingCheckIn({
          'face_photo': facePhotoBase64,
          'fingerprint_data': fingerprintData,
          'timestamp': DateTime.now().toIso8601String(),
        });
        debugPrint('✅ Check-in saved offline');
      } catch (dbError) {
        debugPrint('❌ Failed to save offline: $dbError');
      }
      
      return {
        'success': false,
        'offline': true,
        'error': 'Network error: ${e.toString()}',
        'message': 'Saved offline. Will sync when online.',
      };
    }
  }

  @override
  Future<Map<String, dynamic>> checkInWithBeacon({
    required String beaconId,
    required String facePhotoBase64,
    required String fingerprintData,
  }) async {
    try {
      debugPrint('📤 Repository: checkInWithBeacon called');
      debugPrint('  - Beacon ID: $beaconId');
      debugPrint('  - Face photo size: ${facePhotoBase64.length} bytes');
      debugPrint('  - Fingerprint size: ${fingerprintData.length} chars');
      
      final response = await _remoteDataSource.checkIn({
        'beacon_id': beaconId,
        'face_photo': facePhotoBase64,
        'fingerprint_data': fingerprintData,
      });
      
      debugPrint('📥 Repository: checkInWithBeacon response: $response');
      
      if (response['success'] == true) {
        return response;
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Check-in failed',
          'offline': false,
        };
      }
      
    } catch (e) {
      debugPrint('❌ Network error, saving beacon check-in offline: $e');
      
      try {
        await _db.insertPendingCheckIn({
          'face_photo': facePhotoBase64,
          'fingerprint_data': fingerprintData,
          'beacon_id': beaconId,
          'timestamp': DateTime.now().toIso8601String(),
        });
        debugPrint('✅ Beacon check-in saved offline');
      } catch (dbError) {
        debugPrint('❌ Failed to save offline: $dbError');
      }
      
      return {
        'success': false,
        'offline': true,
        'error': 'Network error: ${e.toString()}',
        'message': 'Saved offline. Will sync when online.',
      };
    }
  }

  // ============================================================
  // CHECKOUT
  // ============================================================
  @override
  Future<Map<String, dynamic>> checkOut({
    required String facePhotoBase64,
    required String fingerprintData,
    String? checkoutReason,
    bool emergencyOverride = false,
  }) async {
    try {
      debugPrint('📤 Repository: checkOut called');
      
      final Map<String, dynamic> requestBody = {
        'face_photo': facePhotoBase64,
        'fingerprint_data': fingerprintData,
      };
      
      if (checkoutReason != null && checkoutReason.isNotEmpty) {
        requestBody['checkout_reason'] = checkoutReason;
      }
      
      if (emergencyOverride) {
        requestBody['emergency_override'] = true;
      }
      
      debugPrint('  - Request body keys: ${requestBody.keys}');
      debugPrint('  - Face photo size: ${facePhotoBase64.length} bytes');
      debugPrint('  - Fingerprint size: ${fingerprintData.length} chars');
      if (checkoutReason != null) {
        debugPrint('  - Checkout reason: $checkoutReason');
      }
      if (emergencyOverride) {
        debugPrint('  - Emergency override: YES');
      }
      
      final response = await _remoteDataSource.checkOut(requestBody);
      
      debugPrint('📥 Repository: checkOut response: $response');
      
      if (response['success'] == true) {
        final data = response['data'] ?? {};
        final pending = data['pending_verifications'] ?? 0;
        final missed = data['missed_verifications'] ?? 0;
        
        if (pending > 0 || missed > 0) {
          debugPrint('⚠️ Checkout with verification issues:');
          debugPrint('   Pending: $pending');
          debugPrint('   Missed: $missed');
        }
        
        return response;
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Checkout failed',
          'code': response['code'],
          'action_required': response['action_required'],
        };
      }
      
    } catch (e) {
      debugPrint('❌ Network error during checkout: $e');
      
      try {
        await _db.insertPendingCheckOut({
          'face_photo': facePhotoBase64,
          'fingerprint_data': fingerprintData,
          'checkout_reason': checkoutReason,
          'emergency_override': emergencyOverride,
          'timestamp': DateTime.now().toIso8601String(),
        });
        debugPrint('✅ Check-out saved offline');
      } catch (dbError) {
        debugPrint('❌ Failed to save offline: $dbError');
      }
      
      return {
        'success': false,
        'offline': true,
        'error': 'Network error: ${e.toString()}',
        'message': 'Saved offline. Will sync when online.',
      };
    }
  }

  // ============================================================
  // VERIFICATION
  // ============================================================
  @override
  Future<Map<String, dynamic>> getVerificationStatus() async {
    try {
      debugPrint('📤 Repository: getVerificationStatus called');
      final response = await _remoteDataSource.getVerificationStatus();
      debugPrint('📥 Repository: getVerificationStatus response: $response');
      
      if (response['success'] == true) {
        return response;
      } else {
        return {
          'success': true,
          'status': {
            'random_verifications': {
              'pending': 0,
              'missed': 0,
              'completed': 0,
              'total_required': 0,
            },
            'verification_details': [],
          },
        };
      }
    } catch (e) {
      debugPrint('❌ Error getting verification status: $e');
      return {
        'success': true,
        'status': {
          'random_verifications': {
            'pending': 0,
            'missed': 0,
            'completed': 0,
            'total_required': 0,
          },
          'verification_details': [],
        },
      };
    }
  }

  @override
  Future<Map<String, dynamic>> checkRandomVerification() async {
    try {
      debugPrint('📤 Repository: checkRandomVerification called');
      final response = await _remoteDataSource.checkRandomVerification();
      debugPrint('📥 Repository: checkRandomVerification response: $response');
      return response;
    } catch (e) {
      debugPrint('❌ Error checking random verification: $e');
      return {
        'success': false,
        'error': e.toString(),
        'needs_verification': false,
      };
    }
  }

  @override
  Future<Map<String, dynamic>> submitVerification({
    required int verificationId,
    required String verificationType,
    String? facePhoto,
    String? fingerprintData,
  }) async {
    try {
      debugPrint('📤 Repository: submitVerification called');
      debugPrint('  - Verification ID: $verificationId');
      debugPrint('  - Type: $verificationType');
      
      Map<String, dynamic> requestData = {
        'verification_id': verificationId,
      };
      
      if (verificationType == 'face' && facePhoto != null) {
        requestData['face_photo'] = facePhoto;
        debugPrint('  - Face photo size: ${facePhoto.length} bytes');
      } else if (verificationType == 'fingerprint' && fingerprintData != null) {
        requestData['fingerprint_data'] = fingerprintData;
        debugPrint('  - Fingerprint data size: ${fingerprintData.length} chars');
      } else {
        return {
          'success': false,
          'error': 'No verification data provided',
        };
      }
      
      final response = await _remoteDataSource.submitVerification(
        verificationId,
        requestData,
      );
      
      debugPrint('📥 Repository: submitVerification response: $response');
      return response;
      
    } catch (e) {
      debugPrint('❌ Error submitting verification: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // ============================================================
  // ATTENDANCE
  // ============================================================
  @override
  Future<List<AttendanceEntity>> getAttendanceHistory({int days = 30}) async {
    try {
      final response = await _remoteDataSource.getAttendanceHistory(days: days);
      if (response['success'] && response['attendance'] != null) {
        final List list = response['attendance'];
        return list.map((json) => AttendanceEntity.fromJson(json)).toList();
      }
      return const [];
    } catch (e) {
      debugPrint('❌ Error loading history: $e');
      return const [];
    }
  }

  @override
  Future<TodayAttendanceEntity> getTodayAttendance() async {
    try {
      final response = await _remoteDataSource.getTodayAttendance();
      if (response['success']) {
        return TodayAttendanceEntity.fromJson(response);
      }
      return const TodayAttendanceEntity(
        hasCheckedIn: false,
        hasCheckedOut: false,
      );
    } catch (e) {
      debugPrint('❌ Error loading today attendance: $e');
      return const TodayAttendanceEntity(
        hasCheckedIn: false,
        hasCheckedOut: false,
      );
    }
  }

  @override
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      return await _remoteDataSource.getDashboardStats();
    } catch (e) {
      debugPrint('❌ Error loading dashboard stats: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  @override
  Future<ScheduleEntity> getMySchedule() async {
    try {
      final response = await _remoteDataSource.getMySchedule();
      if (response['success'] && response['schedule'] != null) {
        return ScheduleEntity.fromJson(response['schedule']);
      }
      return const ScheduleEntity(
        type: 'fixed',
        name: 'Default Schedule',
        startTime: '09:00 AM',
        endTime: '05:00 PM',
        lateThreshold: 15,
        earlyThreshold: 15,
      );
    } catch (e) {
      debugPrint('❌ Error loading schedule: $e');
      return const ScheduleEntity(
        type: 'fixed',
        name: 'Default Schedule',
        startTime: '09:00 AM',
        endTime: '05:00 PM',
        lateThreshold: 15,
        earlyThreshold: 15,
      );
    }
  }

  @override
  Future<Map<String, dynamic>> getMyShiftInfo() async {
    try {
      return await _remoteDataSource.getMyShiftInfo();
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  @override
  Future<Map<String, dynamic>> getEmployeeProfile() async {
    try {
      return await _remoteDataSource.getEmployeeProfile();
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  @override
  Future<Map<String, dynamic>> getBeacons() async {
    try {
      return await _remoteDataSource.getBeacons();
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // ============================================================
  // LEAVE
  // ============================================================
  @override
  Future<Map<String, dynamic>> applyLeave(Map<String, dynamic> data) async {
    try {
      return await _remoteDataSource.applyLeave(data);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  @override
  Future<Map<String, dynamic>> getLeaveHistory() async {
    try {
      return await _remoteDataSource.getLeaveHistory();
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  @override
  Future<Map<String, dynamic>> getLeaveBalance() async {
    try {
      return await _remoteDataSource.getLeaveBalance();
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  @override
  Future<Map<String, dynamic>> cancelLeave(int leaveId) async {
    try {
      return await _remoteDataSource.cancelLeave(leaveId);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // ============================================================
  // COMPANY
  // ============================================================
  @override
  Future<Map<String, dynamic>> getCompanies() async {
    try {
      return await _remoteDataSource.getCompanies();
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  @override
  Future<Map<String, dynamic>> getDepartmentsByCompany(int companyId) async {
    try {
      return await _remoteDataSource.getDepartmentsByCompany(companyId);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // ============================================================
  // SYNC
  // ============================================================
  @override
  Future<Map<String, dynamic>> syncAllData() async {
    try {
      return await _remoteDataSource.syncAllData();
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  @override
  Future<Map<String, dynamic>> syncOfflineData(Map<String, dynamic> data) async {
    try {
      return await _remoteDataSource.syncOfflineData(data);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }
}