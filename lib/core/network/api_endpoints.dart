// lib/core/network/api_endpoints.dart
import '../config/env.dart';

class ApiEndpoints {
  // Base URL (without /api)
  static String get baseUrl => Env.baseUrl;
  
  static String _api(String path) => '/api$path';
  
  // Auth Endpoints
  static String get employeeLogin => _api('/employee/login/');
  static String get employeeRegister => _api('/employee/register/');
  static String get employeeForgotPassword => _api('/employee/forgot-password/');
  static String get employeeResetPassword => _api('/employee/reset-password/');
  
  // Work Settings
  static String get workSettings => _api('/work-settings/');
  
  // Employee Endpoints
  static String get employeeProfile => _api('/employee/profile/');
  static String get mySchedule => _api('/my-schedule/');
  static String get myShiftInfo => _api('/my-shift-info/');
  static String get dashboardStats => _api('/stats/dashboard/');
  static String get monthlyStats => _api('/stats/monthly/');
  
  // ============================================================
  // ATTENDANCE ENDPOINTS
  // ============================================================
  static String get checkIn => _api('/attendance/check-in/');
  static String get checkOut => _api('/attendance/check-out/');
  static String get randomVerification => _api('/attendance/random-verification/');
  static String get verificationStatus => _api('/attendance/verification-status/');
  
  // ✅ Submit verification with ID
  static String submitRandomVerification(int id) => _api('/attendance/random-verification/$id/');
  
  static String get attendanceHistory => _api('/attendance/history/');
  static String get todayAttendance => _api('/attendance/today/');
  
  // Leave Endpoints
  static String get applyLeave => _api('/leave/apply/');
  static String get leaveHistory => _api('/leave/history/');
  static String get leaveBalance => _api('/leave/balance/');
  static String get cancelLeave => _api('/leave/cancel/');
  
  // Company Endpoints
  static String get companies => _api('/companies/');
  static String get departmentsByCompany => _api('/companies/');
  
  // Beacons
  static String get beacons => _api('/beacons/');
  
  // Sync
  static String get syncAllData => _api('/sync/all-data/');
  static String get syncOfflineData => _api('/sync/offline-data/');
  
  // Health Check
  static String get healthCheck => '/health/';
}