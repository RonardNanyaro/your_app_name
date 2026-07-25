class AttendanceRecord {
  final int id;
  final String date;
  final String? checkIn;
  final String? checkOut;
  final String status;
  
  AttendanceRecord({
    required this.id,
    required this.date,
    this.checkIn,
    this.checkOut,
    required this.status,
  });
  
  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'],
      date: json['date'],
      checkIn: json['check_in'],
      checkOut: json['check_out'],
      status: json['status'],
    );
  }
}

class TodayAttendance {
  final bool hasCheckedIn;
  final bool hasCheckedOut;
  final String? checkInTime;
  final String? checkOutTime;
  
  TodayAttendance({
    required this.hasCheckedIn,
    required this.hasCheckedOut,
    this.checkInTime,
    this.checkOutTime,
  });
  
  factory TodayAttendance.fromJson(Map<String, dynamic> json) {
    return TodayAttendance(
      hasCheckedIn: json['has_checked_in'] ?? false,
      hasCheckedOut: json['has_checked_out'] ?? false,
      checkInTime: json['check_in_time'],
      checkOutTime: json['check_out_time'],
    );
  }
}

class DashboardStats {
  final int workingDays;
  final int presentDays;
  final int absentDays;
  final double attendancePercentage;
  
  DashboardStats({
    required this.workingDays,
    required this.presentDays,
    required this.absentDays,
    required this.attendancePercentage,
  });
  
  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      workingDays: json['working_days'] ?? 0,
      presentDays: json['present_days'] ?? 0,
      absentDays: json['absent_days'] ?? 0,
      attendancePercentage: (json['attendance_percentage'] ?? 0).toDouble(),
    );
  }
}