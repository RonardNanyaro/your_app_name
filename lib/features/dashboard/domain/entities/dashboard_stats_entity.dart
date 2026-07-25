import 'package:equatable/equatable.dart';

class DashboardStatsEntity extends Equatable {
  // Core stats
  final int workingDays;
  final int presentDays;
  final int lateDays;
  final int earlyDepartures;
  final int leaveDays;
  final int absentDays;
  final double attendancePercentage;
  
  // Today's stats
  final int presentToday;
  final int absentToday;
  final int lateToday;
  final int onLeaveToday;
  final bool todayIsWorking;
  
  // Schedule info
  final String scheduleType;
  final List<int> workingDaysList;
  final int totalEmployees;
  
  // Recent activity
  final List<Map<String, dynamic>> recentActivities;
  final String lastUpdated;

  const DashboardStatsEntity({
    this.workingDays = 0,
    this.presentDays = 0,
    this.lateDays = 0,
    this.earlyDepartures = 0,
    this.leaveDays = 0,
    this.absentDays = 0,
    this.attendancePercentage = 0.0,
    this.presentToday = 0,
    this.absentToday = 0,
    this.lateToday = 0,
    this.onLeaveToday = 0,
    this.todayIsWorking = true,
    this.scheduleType = 'fixed',
    this.workingDaysList = const [1, 2, 3, 4, 5],
    this.totalEmployees = 0,
    this.recentActivities = const [],
    this.lastUpdated = '',
  });

  factory DashboardStatsEntity.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] ?? json;
    
    return DashboardStatsEntity(
      // Core stats
      workingDays: stats['working_days'] ?? 0,
      presentDays: stats['present_days'] ?? 0,
      lateDays: stats['late_days'] ?? 0,
      earlyDepartures: stats['early_departures'] ?? 0,
      leaveDays: stats['leave_days'] ?? 0,
      absentDays: stats['absent_days'] ?? 0,
      attendancePercentage: (stats['attendance_percentage'] ?? 0).toDouble(),
      
      // Today's stats
      presentToday: stats['present_today'] ?? 0,
      absentToday: stats['absent_today'] ?? 0,
      lateToday: stats['late_today'] ?? 0,
      onLeaveToday: stats['on_leave_today'] ?? 0,
      todayIsWorking: stats['today_is_working'] ?? true,
      
      // Schedule info
      scheduleType: stats['schedule_type'] ?? 'fixed',
      workingDaysList: List<int>.from(stats['working_days_list'] ?? [1, 2, 3, 4, 5]),
      totalEmployees: stats['total_employees'] ?? 0,
      
      // Recent activity
      recentActivities: (stats['recent_activities'] as List?)
          ?.map((e) => Map<String, dynamic>.from(e))
          .toList() ?? [],
      lastUpdated: stats['last_updated'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'working_days': workingDays,
      'present_days': presentDays,
      'late_days': lateDays,
      'early_departures': earlyDepartures,
      'leave_days': leaveDays,
      'absent_days': absentDays,
      'attendance_percentage': attendancePercentage,
      'present_today': presentToday,
      'absent_today': absentToday,
      'late_today': lateToday,
      'on_leave_today': onLeaveToday,
      'today_is_working': todayIsWorking,
      'schedule_type': scheduleType,
      'working_days_list': workingDaysList,
      'total_employees': totalEmployees,
      'recent_activities': recentActivities,
      'last_updated': lastUpdated,
    };
  }

  // ============================================================
  // HELPER GETTERS
  // ============================================================
  double get attendanceRate {
    final totalPresent = presentDays + lateDays;
    if (workingDays == 0) return 0.0;
    return (totalPresent / workingDays) * 100;
  }

  int get totalPresentOrLate => presentDays + lateDays;
  int get totalAbsentOrLeave => absentDays + leaveDays;

  bool get hasRecentActivity => recentActivities.isNotEmpty;
  bool get hasData => workingDays > 0;

  // ============================================================
  // EMPTY INSTANCE
  // ============================================================
  factory DashboardStatsEntity.empty() {
    return const DashboardStatsEntity();
  }

  @override
  List<Object?> get props => [
    workingDays,
    presentDays,
    lateDays,
    earlyDepartures,
    leaveDays,
    absentDays,
    attendancePercentage,
    presentToday,
    absentToday,
    lateToday,
    onLeaveToday,
    todayIsWorking,
    scheduleType,
    workingDaysList,
    totalEmployees,
    recentActivities,
    lastUpdated,
  ];
}