import 'package:flutter/material.dart';

// ==================== ENUMS ====================

enum LeaveType {
  annual,
  sick,
  casual,
  unpaid,
  emergency,
}

enum LeaveStatus {
  pending,
  approved,
  rejected,
  cancelled,
}

// ==================== ENTITIES ====================

class LeaveEntity {
  final int id;
  final LeaveType type;
  final LeaveStatus status;
  final String reason;
  final DateTime requestedAt;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? daysCount;
  final DateTime? approvedAt;
  final String? approvedBy;

  LeaveEntity({
    required this.id,
    required this.type,
    required this.status,
    required this.reason,
    required this.requestedAt,
    this.startDate,
    this.endDate,
    this.daysCount,
    this.approvedAt,
    this.approvedBy,
  });

  factory LeaveEntity.fromJson(Map<String, dynamic> json) {
    return LeaveEntity(
      id: json['id'] ?? 0,
      type: _parseLeaveType(json['leave_type'] ?? ''),
      status: _parseLeaveStatus(json['status'] ?? 'pending'),
      reason: json['reason'] ?? '',
      requestedAt: DateTime.parse(json['requested_at'] ?? DateTime.now().toIso8601String()),
      startDate: json['start_date'] != null ? DateTime.parse(json['start_date']) : null,
      endDate: json['end_date'] != null ? DateTime.parse(json['end_date']) : null,
      daysCount: json['days_count'],
      approvedAt: json['approved_at'] != null ? DateTime.parse(json['approved_at']) : null,
      approvedBy: json['approved_by'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'leave_type': type.name,
      'status': status.name,
      'reason': reason,
      'requested_at': requestedAt.toIso8601String(),
      'start_date': startDate?.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'days_count': daysCount,
      'approved_at': approvedAt?.toIso8601String(),
      'approved_by': approvedBy,
    };
  }

  // Helper methods for UI
  String getTypeDisplayName() {
    switch (type) {
      case LeaveType.annual:
        return 'Annual Leave';
      case LeaveType.sick:
        return 'Sick Leave';
      case LeaveType.casual:
        return 'Casual Leave';
      case LeaveType.unpaid:
        return 'Unpaid Leave';
      case LeaveType.emergency:
        return 'Emergency Leave';
    }
  }

  String getStatusDisplayName() {
    switch (status) {
      case LeaveStatus.pending:
        return 'Pending';
      case LeaveStatus.approved:
        return 'Approved';
      case LeaveStatus.rejected:
        return 'Rejected';
      case LeaveStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color getTypeColor() {
    switch (type) {
      case LeaveType.annual:
        return Colors.blue;
      case LeaveType.sick:
        return Colors.red;
      case LeaveType.casual:
        return Colors.green;
      case LeaveType.unpaid:
        return Colors.orange;
      case LeaveType.emergency:
        return Colors.purple;
    }
  }

  Color getStatusColor() {
    switch (status) {
      case LeaveStatus.pending:
        return Colors.orange;
      case LeaveStatus.approved:
        return Colors.green;
      case LeaveStatus.rejected:
        return Colors.red;
      case LeaveStatus.cancelled:
        return Colors.grey;
    }
  }

  IconData getStatusIcon() {
    switch (status) {
      case LeaveStatus.pending:
        return Icons.hourglass_empty;
      case LeaveStatus.approved:
        return Icons.check_circle;
      case LeaveStatus.rejected:
        return Icons.cancel;
      case LeaveStatus.cancelled:
        return Icons.remove_circle;
    }
  }

  // Helper parsers
  static LeaveType _parseLeaveType(String value) {
    switch (value.toLowerCase()) {
      case 'annual':
      case 'annual_leave':
        return LeaveType.annual;
      case 'sick':
      case 'sick_leave':
        return LeaveType.sick;
      case 'casual':
      case 'casual_leave':
        return LeaveType.casual;
      case 'unpaid':
      case 'unpaid_leave':
        return LeaveType.unpaid;
      case 'emergency':
      case 'emergency_leave':
        return LeaveType.emergency;
      default:
        return LeaveType.annual;
    }
  }

  static LeaveStatus _parseLeaveStatus(String value) {
    switch (value.toLowerCase()) {
      case 'approved':
        return LeaveStatus.approved;
      case 'rejected':
        return LeaveStatus.rejected;
      case 'cancelled':
        return LeaveStatus.cancelled;
      default:
        return LeaveStatus.pending;
    }
  }
}

// ==================== LEAVE BALANCE ====================

class LeaveBalance {
  final int annual;
  final int sick;
  final int casual;
  final int unpaid;
  final int emergency;
  final int totalUsed;
  final int totalAvailable;

  LeaveBalance({
    required this.annual,
    required this.sick,
    required this.casual,
    required this.unpaid,
    required this.emergency,
    required this.totalUsed,
    required this.totalAvailable,
  });

  factory LeaveBalance.fromJson(Map<String, dynamic> json) {
    return LeaveBalance(
      annual: json['annual'] ?? 0,
      sick: json['sick'] ?? 0,
      casual: json['casual'] ?? 0,
      unpaid: json['unpaid'] ?? 0,
      emergency: json['emergency'] ?? 0,
      totalUsed: json['total_used'] ?? 0,
      totalAvailable: json['total_available'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'annual': annual,
      'sick': sick,
      'casual': casual,
      'unpaid': unpaid,
      'emergency': emergency,
      'total_used': totalUsed,
      'total_available': totalAvailable,
    };
  }
}
