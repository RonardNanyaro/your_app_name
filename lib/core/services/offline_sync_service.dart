import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../../features/attendance/data/datasources/attendance_remote_datasource.dart';
import '../../features/leave/data/datasources/leave_remote_datasource.dart';

class OfflineSyncService {
  final DatabaseHelper _db = DatabaseHelper();
  final AttendanceRemoteDataSource? _attendanceDataSource;
  final LeaveRemoteDataSource? _leaveDataSource;
  
  bool _isSyncing = false;
  final Connectivity _connectivity = Connectivity();
  
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  OfflineSyncService({
    AttendanceRemoteDataSource? attendanceDataSource,
    LeaveRemoteDataSource? leaveDataSource,
  }) : _attendanceDataSource = attendanceDataSource,
       _leaveDataSource = leaveDataSource {
    _listenToConnectivity();
  }

  void _listenToConnectivity() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      final hasInternet = results.any((result) => 
        result == ConnectivityResult.wifi ||
        result == ConnectivityResult.mobile ||
        result == ConnectivityResult.ethernet
      );
      
      if (hasInternet) {
        _syncAllPendingData();
      }
    });
  }

  Future<void> _syncAllPendingData() async {
    if (_isSyncing) return;
    _isSyncing = true;
    
    try {
      await _syncPendingCheckIns();
      await _syncPendingCheckOuts();
      await _syncPendingLeaves();
      
      await _db.deleteSyncedRecords();
    } catch (e) {
      debugPrint('Sync error: $e');
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _syncPendingCheckIns() async {
    final pendingCheckIns = await _db.getPendingCheckIns();
    
    // ✅ FIX: Assign to local variable before the loop
    final attendanceDataSource = _attendanceDataSource;
    if (attendanceDataSource == null) return;
    
    for (final checkIn in pendingCheckIns) {
      try {
        final response = await attendanceDataSource.checkIn({
          'face_photo': checkIn['face_photo'],
          'fingerprint_data': checkIn['fingerprint_data'],
          if (checkIn['beacon_id'] != null) 'beacon_id': checkIn['beacon_id'],
        });
        
        if (response['success'] == true) {
          await _db.markCheckInSynced(checkIn['id']);
        }
      } catch (e) {
        debugPrint('Failed to sync check-in ${checkIn['id']}: $e');
      }
    }
  }

  Future<void> _syncPendingCheckOuts() async {
    final pendingCheckOuts = await _db.getPendingCheckOuts();
    
    // ✅ FIX: Assign to local variable before the loop
    final attendanceDataSource = _attendanceDataSource;
    if (attendanceDataSource == null) return;
    
    for (final checkOut in pendingCheckOuts) {
      try {
        final response = await attendanceDataSource.checkOut({
          'face_photo': checkOut['face_photo'],
          'fingerprint_data': checkOut['fingerprint_data'],
        });
        
        if (response['success'] == true) {
          await _db.markCheckOutSynced(checkOut['id']);
        }
      } catch (e) {
        debugPrint('Failed to sync check-out ${checkOut['id']}: $e');
      }
    }
  }

  Future<void> _syncPendingLeaves() async {
    final pendingLeaves = await _db.getPendingLeaves();
    
    // ✅ FIX: Assign to local variable before the loop
    final leaveDataSource = _leaveDataSource;
    if (leaveDataSource == null) return;
    
    for (final leave in pendingLeaves) {
      try {
        final response = await leaveDataSource.applyLeave({
          'leave_type': leave['leave_type'],
          'reason': leave['reason'],
          'start_date': leave['start_date'],
          'end_date': leave['end_date'],
        });
        
        if (response['success'] == true) {
          await _db.markLeaveSynced(leave['id']);
        }
      } catch (e) {
        debugPrint('Failed to sync leave ${leave['id']}: $e');
      }
    }
  }

  Future<bool> hasPendingSync() async {
    final pendingCheckIns = await _db.getPendingCheckIns();
    final pendingCheckOuts = await _db.getPendingCheckOuts();
    final pendingLeaves = await _db.getPendingLeaves();
    
    return pendingCheckIns.isNotEmpty ||
           pendingCheckOuts.isNotEmpty ||
           pendingLeaves.isNotEmpty;
  }

  Future<void> forceSync() async {
    await _syncAllPendingData();
  }

  void dispose() {
     _connectivitySubscription?.cancel();
  }
}