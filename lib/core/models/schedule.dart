class ShiftInfo {
  final String type;
  final String name;
  final String startTime;
  final String endTime;
  final int lateThreshold;
  final int earlyThreshold;
  
  ShiftInfo({
    required this.type,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.lateThreshold,
    required this.earlyThreshold,
  });
  
  factory ShiftInfo.fromJson(Map<String, dynamic> json) {
    return ShiftInfo(
      type: json['type'] ?? 'fixed',
      name: json['name'] ?? 'Default Schedule',
      startTime: json['start_time'] ?? '09:00 AM',
      endTime: json['end_time'] ?? '05:00 PM',
      lateThreshold: json['late_threshold'] ?? 15,
      earlyThreshold: json['early_threshold'] ?? 15,
    );
  }
}

class RandomVerification {
  final int id;
  final String verificationType;
  final String scheduledTime;
  final String status;
  final String? completedTime;
  
  RandomVerification({
    required this.id,
    required this.verificationType,
    required this.scheduledTime,
    required this.status,
    this.completedTime,
  });
  
  factory RandomVerification.fromJson(Map<String, dynamic> json) {
    return RandomVerification(
      id: json['id'],
      verificationType: json['verification_type'] ?? 'face',
      scheduledTime: json['scheduled_time'] ?? '',
      status: json['status'] ?? 'pending',
      completedTime: json['completed_time'],
    );
  }
}