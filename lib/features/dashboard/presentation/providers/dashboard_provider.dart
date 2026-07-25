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
  // DASHBOARD STATS GETTERS - FIXED ✅
  // ============================================================
  double get attendanceRate {
    if (_stats == null) return 0.0;
    final totalDays = _stats!.workingDays;
    final presentDays = _stats!.presentDays;
    final lateDays = _stats!.lateDays;
    final totalPresent = presentDays + lateDays;
    
    if (totalDays == 0) return 0.0;
    return (totalPresent / totalDays) * 100;
  }

  int get totalWorkingDays => _stats?.workingDays ?? 0;
  int get totalPresentDays => _stats?.presentDays ?? 0;
  int get totalLateDays => _stats?.lateDays ?? 0;
  int get totalAbsentDays => _stats?.absentDays ?? 0;
  int get totalEarlyDepartures => _stats?.earlyDepartures ?? 0;
  
  // Additional useful getters
  int get totalLeaveDays => _stats?.leaveDays ?? 0;
  double get attendancePercentage => _stats?.attendancePercentage ?? 0.0;
  bool get todayIsWorking => _stats?.todayIsWorking ?? true;
  String get scheduleType => _stats?.scheduleType ?? 'fixed';
  List<int> get workingDaysList => _stats?.workingDaysList ?? [1, 2, 3, 4, 5];
  int get totalEmployees => _stats?.totalEmployees ?? 0;
  List<Map<String, dynamic>> get recentActivities => _stats?.recentActivities ?? [];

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
  // REFRESH
  // ============================================================
  Future<void> refresh() async {
    await loadDashboardData();
  }
}