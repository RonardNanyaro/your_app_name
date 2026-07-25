class AttendanceEntity {
  final int id;
  final String date;
  final String? checkIn;
  final String? checkOut;
  final String status;
  final int verifiedCount;

  const AttendanceEntity({
    required this.id,
    required this.date,
    this.checkIn,
    this.checkOut,
    required this.status,
    this.verifiedCount = 0,
  });

  factory AttendanceEntity.fromJson(Map<String, dynamic> json) {
    return AttendanceEntity(
      id: json['id'] ?? 0,
      date: json['date'] ?? '',
      checkIn: json['check_in'],
      checkOut: json['check_out'],
      status: json['status'] ?? 'absent',
      verifiedCount: json['verified_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'check_in': checkIn,
      'check_out': checkOut,
      'status': status,
      'verified_count': verifiedCount,
    };
  }
}

class TodayAttendanceEntity {
  final bool hasCheckedIn;
  final bool hasCheckedOut;
  final String? checkInTime;
  final String? checkOutTime;

  const TodayAttendanceEntity({
    required this.hasCheckedIn,
    required this.hasCheckedOut,
    this.checkInTime,
    this.checkOutTime,
  });

  factory TodayAttendanceEntity.fromJson(Map<String, dynamic> json) {
    return TodayAttendanceEntity(
      hasCheckedIn: json['has_checked_in'] ?? false,
      hasCheckedOut: json['has_checked_out'] ?? false,
      checkInTime: json['check_in_time'],
      checkOutTime: json['check_out_time'],
    );
  }
}

class ScheduleEntity {
  final String type;
  final String name;
  final String startTime;
  final String endTime;
  final int lateThreshold;
  final int earlyThreshold;

  const ScheduleEntity({
    required this.type,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.lateThreshold,
    required this.earlyThreshold,
  });

  factory ScheduleEntity.fromJson(Map<String, dynamic> json) {
    return ScheduleEntity(
      type: json['type'] ?? 'fixed',
      name: json['name'] ?? 'Default Schedule',
      startTime: json['start_time'] ?? '09:00 AM',
      endTime: json['end_time'] ?? '05:00 PM',
      lateThreshold: json['late_threshold'] ?? 15,
      earlyThreshold: json['early_threshold'] ?? 15,
    );
  }
}

class RandomVerificationEntity {
  final int id;
  final String verificationType;
  final String scheduledTime;
  final String status;
  final String? completedTime;

  const RandomVerificationEntity({
    required this.id,
    required this.verificationType,
    required this.scheduledTime,
    required this.status,
    this.completedTime,
  });

  factory RandomVerificationEntity.fromJson(Map<String, dynamic> json) {
    return RandomVerificationEntity(
      id: json['id'] ?? 0,
      verificationType: json['verification_type'] ?? 'face',
      scheduledTime: json['scheduled_time'] ?? '',
      status: json['status'] ?? 'pending',
      completedTime: json['completed_time'],
    );
  }
}