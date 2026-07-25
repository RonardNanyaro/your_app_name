// lib/features/attendance/data/datasources/attendance_remote_datasource.dart
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';

class AttendanceRemoteDataSource {
  final ApiClient _apiClient;

  AttendanceRemoteDataSource(this._apiClient);

  // ============================================================
  // CHECK-IN
  // ============================================================
  Future<Map<String, dynamic>> checkIn(Map<String, dynamic> data) async {
    return await _apiClient.post(ApiEndpoints.checkIn, data: data);
  }

  // ============================================================
  // CHECKOUT
  // ============================================================
  Future<Map<String, dynamic>> checkOut(Map<String, dynamic> data) async {
    return await _apiClient.post(ApiEndpoints.checkOut, data: data);
  }

  // ============================================================
  // VERIFICATION STATUS
  // ============================================================
  Future<Map<String, dynamic>> getVerificationStatus() async {
    return await _apiClient.get(ApiEndpoints.verificationStatus);
  }

  // ============================================================
  // CHECK RANDOM VERIFICATION
  // ============================================================
  Future<Map<String, dynamic>> checkRandomVerification() async {
    return await _apiClient.get(ApiEndpoints.randomVerification);
  }

  // ============================================================
  // SUBMIT VERIFICATION
  // ============================================================
  Future<Map<String, dynamic>> submitVerification(
    int verificationId,
    Map<String, dynamic> data,
  ) async {
    return await _apiClient.post(
      ApiEndpoints.submitRandomVerification(verificationId),
      data: data,
    );
  }

  // ============================================================
  // ATTENDANCE HISTORY
  // ============================================================
  Future<Map<String, dynamic>> getAttendanceHistory({int days = 30}) async {
    return await _apiClient.get(
      ApiEndpoints.attendanceHistory,
      queryParams: {'days': days},
    );
  }

  // ============================================================
  // TODAY ATTENDANCE
  // ============================================================
  Future<Map<String, dynamic>> getTodayAttendance() async {
    return await _apiClient.get(ApiEndpoints.todayAttendance);
  }

  // ============================================================
  // DASHBOARD STATS
  // ============================================================
  Future<Map<String, dynamic>> getDashboardStats() async {
    return await _apiClient.get(ApiEndpoints.dashboardStats);
  }

  // ============================================================
  // MY SCHEDULE
  // ============================================================
  Future<Map<String, dynamic>> getMySchedule() async {
    return await _apiClient.get(ApiEndpoints.mySchedule);
  }

  // ============================================================
  // MY SHIFT INFO
  // ============================================================
  Future<Map<String, dynamic>> getMyShiftInfo() async {
    return await _apiClient.get(ApiEndpoints.myShiftInfo);
  }

  // ============================================================
  // EMPLOYEE PROFILE
  // ============================================================
  Future<Map<String, dynamic>> getEmployeeProfile() async {
    return await _apiClient.get(ApiEndpoints.employeeProfile);
  }

  // ============================================================
  // BEACONS
  // ============================================================
  Future<Map<String, dynamic>> getBeacons() async {
    return await _apiClient.get(ApiEndpoints.beacons);
  }

  // ============================================================
  // LEAVE
  // ============================================================
  Future<Map<String, dynamic>> applyLeave(Map<String, dynamic> data) async {
    return await _apiClient.post(ApiEndpoints.applyLeave, data: data);
  }

  Future<Map<String, dynamic>> getLeaveHistory() async {
    return await _apiClient.get(ApiEndpoints.leaveHistory);
  }

  Future<Map<String, dynamic>> getLeaveBalance() async {
    return await _apiClient.get(ApiEndpoints.leaveBalance);
  }

  Future<Map<String, dynamic>> cancelLeave(int leaveId) async {
    return await _apiClient.post(
      '${ApiEndpoints.cancelLeave}$leaveId/',
    );
  }

  // ============================================================
  // COMPANY
  // ============================================================
  Future<Map<String, dynamic>> getCompanies() async {
    return await _apiClient.get(ApiEndpoints.companies);
  }

  Future<Map<String, dynamic>> getDepartmentsByCompany(int companyId) async {
    return await _apiClient.get(
      '${ApiEndpoints.departmentsByCompany}$companyId/departments/',
    );
  }

  // ============================================================
  // SYNC
  // ============================================================
  Future<Map<String, dynamic>> syncAllData() async {
    return await _apiClient.get(ApiEndpoints.syncAllData);
  }

  Future<Map<String, dynamic>> syncOfflineData(Map<String, dynamic> data) async {
    return await _apiClient.post(ApiEndpoints.syncOfflineData, data: data);
  }
}