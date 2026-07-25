// lib/domain/repositories/attendance_repository.dart
import '../entities/attendance_entity.dart';

abstract class AttendanceRepository {
  // ============================================================
  // CHECK-IN
  // ============================================================
  Future<Map<String, dynamic>> checkIn({
    required String facePhotoBase64,
    required String fingerprintData,
  });
  
  Future<Map<String, dynamic>> checkInWithBeacon({
    required String beaconId,
    required String facePhotoBase64,
    required String fingerprintData,
  });
  
  // ============================================================
  // CHECKOUT
  // ============================================================
  Future<Map<String, dynamic>> checkOut({
    required String facePhotoBase64,
    required String fingerprintData,
    String? checkoutReason,
    bool emergencyOverride = false,
  });
  
  // ============================================================
  // VERIFICATION
  // ============================================================
  Future<Map<String, dynamic>> getVerificationStatus();
  Future<Map<String, dynamic>> checkRandomVerification();
  Future<Map<String, dynamic>> submitVerification({
    required int verificationId,
    required String verificationType,
    String? facePhoto,
    String? fingerprintData,
  });
  
  // ============================================================
  // ATTENDANCE
  // ============================================================
  Future<List<AttendanceEntity>> getAttendanceHistory({int days = 30});
  Future<TodayAttendanceEntity> getTodayAttendance();
  Future<Map<String, dynamic>> getDashboardStats();
  Future<ScheduleEntity> getMySchedule();
  Future<Map<String, dynamic>> getMyShiftInfo();
  Future<Map<String, dynamic>> getEmployeeProfile();
  Future<Map<String, dynamic>> getBeacons();
  
  // ============================================================
  // LEAVE
  // ============================================================
  Future<Map<String, dynamic>> applyLeave(Map<String, dynamic> data);
  Future<Map<String, dynamic>> getLeaveHistory();
  Future<Map<String, dynamic>> getLeaveBalance();
  Future<Map<String, dynamic>> cancelLeave(int leaveId);
  
  // ============================================================
  // COMPANY
  // ============================================================
  Future<Map<String, dynamic>> getCompanies();
  Future<Map<String, dynamic>> getDepartmentsByCompany(int companyId);
  
  // ============================================================
  // SYNC
  // ============================================================
  Future<Map<String, dynamic>> syncAllData();
  Future<Map<String, dynamic>> syncOfflineData(Map<String, dynamic> data);
}