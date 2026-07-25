import 'package:flutter/foundation.dart';
import '../../domain/entities/leave_entity.dart';
import '../../domain/repositories/leave_repository.dart';
import '../datasources/leave_remote_datasource.dart';
import '/../../core/database/database_helper.dart';

class LeaveRepositoryImpl implements LeaveRepository {
  final LeaveRemoteDataSource _remoteDataSource;
  final DatabaseHelper _db = DatabaseHelper();

  LeaveRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<LeaveEntity>> getLeaves() async {
    try {
      final res = await _remoteDataSource.getLeaves();
      if (res['success'] && res['leaves'] != null) {
        return (res['leaves'] as List).map((j) => LeaveEntity.fromJson(j)).toList();
      }
      return [];
    } catch(e) { 
      return []; 
    }
  }

  @override
  Future<LeaveBalance> getLeaveBalance() async {
    try {
      final res = await _remoteDataSource.getLeaveBalance();
      if (res['success'] && res['balance'] != null) {
        return LeaveBalance.fromJson(res['balance']);
      }
      return LeaveBalance(
        annual: 14, 
        sick: 10, 
        casual: 6, 
        unpaid: 30, 
        emergency: 3, 
        totalUsed: 0, 
        totalAvailable: 63
      );
    } catch(e) {
      return LeaveBalance(
        annual: 14, 
        sick: 10, 
        casual: 6, 
        unpaid: 30, 
        emergency: 3, 
        totalUsed: 0, 
        totalAvailable: 63
      );
    }
  }

  @override
  Future<Map<String, dynamic>> applyLeave({
    required String leaveType,
    required String reason,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      return await _remoteDataSource.applyLeave({
        'leave_type': leaveType,
        'reason': reason,
        'start_date': startDate?.toIso8601String(),
        'end_date': endDate?.toIso8601String(),
      });
    } catch (e) {
      // OFFLINE MODE
      debugPrint('Network error, saving leave offline: $e');
      
      await _db.insertPendingLeave({
        'leave_type': leaveType,
        'reason': reason,
        'start_date': startDate?.toIso8601String(),
        'end_date': endDate?.toIso8601String(),
        'timestamp': DateTime.now().toIso8601String(),
      });
      
      return {
        'success': true,
        'offline': true,
        'message': 'Leave request saved offline. Will sync when online.',
      };
    }
  }

  @override
  Future<Map<String, dynamic>> cancelLeave(int leaveId) async {
    try {
      return await _remoteDataSource.cancelLeave(leaveId);
    } catch(e) { 
      return {'success': false, 'error': e.toString()}; 
    }
  }
}