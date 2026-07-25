import 'package:flutter/material.dart';
import '../../domain/repositories/leave_repository.dart';
import '../../domain/entities/leave_entity.dart';

class LeaveProvider extends ChangeNotifier {
  final LeaveRepository _repository;
  
  bool _isLoading = false;
  List<LeaveEntity> _leaves = [];
  LeaveBalance? _balance;
  String? _error;

  LeaveProvider(this._repository);

  bool get isLoading => _isLoading;
  List<LeaveEntity> get leaves => _leaves;
  LeaveBalance? get balance => _balance;
  String? get error => _error;

  Future<void> loadAllData() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.wait([
        loadLeaves(),
        loadBalance(),
      ]);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadLeaves() async {
    try {
      _leaves = await _repository.getLeaves();
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<void> loadBalance() async {
    try {
      _balance = await _repository.getLeaveBalance();
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<Map<String, dynamic>> applyLeave({
    required String leaveType,
    required String reason,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final response = await _repository.applyLeave(
        leaveType: leaveType,
        reason: reason,
        startDate: startDate,
        endDate: endDate,
      );
      if (response['success'] == true) {
        await loadLeaves();
        await loadBalance();
      }
      return response;
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> cancelLeave(int leaveId) async {
    try {
      final response = await _repository.cancelLeave(leaveId);
      if (response['success'] == true) {
        await loadLeaves();
        await loadBalance();
      }
      return response;
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
} 