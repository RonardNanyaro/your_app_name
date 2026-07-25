class ApplyLeaveRequest {
  final String leaveType;
  final String reason;
  final String? startDate;
  final String? endDate;

  ApplyLeaveRequest({
    required this.leaveType,
    required this.reason,
    this.startDate,
    this.endDate,
  });

  Map<String, dynamic> toJson() => {
    'leave_type': leaveType,
    'reason': reason,
    'start_date': startDate,
    'end_date': endDate,
  };
}