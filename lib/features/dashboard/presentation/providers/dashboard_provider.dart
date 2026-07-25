// lib/features/dashboard/presentation/providers/dashboard_provider.dart

import 'package:flutter/material.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../../domain/entities/dashboard_stats_entity.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardRepository _repository;
  
  DashboardStatsEntity? _stats;
  bool _isLoading = false;
  String? _error;

  DashboardProvider(this._repository);

  // ============================================================
  // GETTERS
  // ============================================================
  DashboardStatsEntity? get stats => _stats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ============================================================
  // DASHBOARD STATS GETTERS
  // ============================================================
  double get attendanceRate => _stats?.attendanceRate ?? 0.0;
  int get totalWorkingDays => _stats?.workingDays ?? 0;
  int get totalPresentDays => _stats?.presentDays ?? 0;
  int get totalLateDays => _stats?.lateDays ?? 0;
  int get totalAbsentDays => _stats?.absentDays ?? 0;
  int get totalEarlyDepartures => _stats?.earlyDepartures ?? 0;
  int get totalLeaveDays => _stats?.leaveDays ?? 0;
  double get attendancePercentage => _stats?.attendancePercentage ?? 0.0;
  bool get todayIsWorking => _stats?.todayIsWorking ?? true;
  String get scheduleType => _stats?.scheduleType ?? 'fixed';
  List<int> get workingDaysList => _stats?.workingDaysList ?? [1, 2, 3, 4, 5];
  int get totalEmployees => _stats?.totalEmployees ?? 0;
  List<Map<String, dynamic>> get recentActivities => _stats?.recentActivities ?? [];
  
  // Today's stats
  int get presentToday => _stats?.presentToday ?? 0;
  int get absentToday => _stats?.absentToday ?? 0;
  int get lateToday => _stats?.lateToday ?? 0;
  int get onLeaveToday => _stats?.onLeaveToday ?? 0;
  
  // Additional getters
  int get totalPresentOrLate => _stats?.totalPresentOrLate ?? 0;
  int get totalAbsentOrLeave => _stats?.totalAbsentOrLeave ?? 0;
  bool get hasRecentActivity => _stats?.hasRecentActivity ?? false;
  bool get hasData => _stats?.hasData ?? false;
  String get lastUpdated => _stats?.lastUpdated ?? '';

  // ============================================================
  // LOAD DASHBOARD DATA
  // ============================================================
  Future<void> loadDashboardData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _stats = await _repository.getDashboardStats();
    } catch (e) {
      _error = e.toString();
      // ✅ Set empty stats on error to prevent null issues
      _stats = DashboardStatsEntity.empty();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============================================================
  // LOAD HISTORY - Added for compatibility with dashboard_screen
  // ============================================================
  Future<void> loadHistory({int days = 30, bool forceReload = false}) async {
    // This method is called from dashboard_screen.dart during refresh
    // It reloads the dashboard data to get the latest stats
    try {
      if (forceReload) {
        await loadDashboardData();
      }
    } catch (e) {
      debugPrint('Error loading history in DashboardProvider: $e');
    }
  }

  // ============================================================
  // REFRESH
  // ============================================================
  Future<void> refresh() async {
    await loadDashboardData();
  }

  // ============================================================
  // CLEAR ERROR
  // ============================================================
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ============================================================
  // UPDATE STATS MANUALLY (for testing or specific updates)
  // ============================================================
  void updateStats(DashboardStatsEntity newStats) {
    _stats = newStats;
    notifyListeners();
  }
}