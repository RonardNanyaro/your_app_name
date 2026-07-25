import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/material.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      String path = join(await getDatabasesPath(), 'attendance_app.db');
      debugPrint('📁 Database path: $path');
      
      return await openDatabase(
        path,
        version: 2, // ✅ Increment version for new tables
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    } catch (e) {
      debugPrint('❌ Database init error: $e');
      rethrow;
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    debugPrint('📊 Creating database tables...');
    
    // Pending check-ins table
    await db.execute('''
      CREATE TABLE pending_check_ins(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        face_photo TEXT NOT NULL,
        fingerprint_data TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        beacon_id TEXT,
        synced INTEGER DEFAULT 0
      )
    ''');

    // Pending check-outs table
    await db.execute('''
      CREATE TABLE pending_check_outs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        face_photo TEXT NOT NULL,
        fingerprint_data TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');

    // Pending leave requests table
    await db.execute('''
      CREATE TABLE pending_leave_requests(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        leave_type TEXT NOT NULL,
        reason TEXT NOT NULL,
        start_date TEXT,
        end_date TEXT,
        timestamp TEXT NOT NULL,
        synced INTEGER DEFAULT 0
      )
    ''');

    // Offline attendance records
    await db.execute('''
      CREATE TABLE offline_attendance(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        check_in TEXT,
        check_out TEXT,
        status TEXT,
        synced INTEGER DEFAULT 0
      )
    ''');
    
    // ✅ NEW: Pending verifications table (for random verifications)
    await db.execute('''
      CREATE TABLE pending_verifications(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        verification_id INTEGER,
        verification_type TEXT,
        face_photo TEXT,
        fingerprint_data TEXT,
        timestamp TEXT,
        synced INTEGER DEFAULT 0
      )
    ''');
    
    // ✅ Create indexes for better performance
    await db.execute('''
      CREATE INDEX idx_pending_check_ins_synced ON pending_check_ins(synced)
    ''');
    await db.execute('''
      CREATE INDEX idx_pending_check_outs_synced ON pending_check_outs(synced)
    ''');
    await db.execute('''
      CREATE INDEX idx_pending_verifications_synced ON pending_verifications(synced)
    ''');
    
    debugPrint('✅ Database tables created successfully');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    debugPrint('🔄 Upgrading database from $oldVersion to $newVersion');
    
    if (oldVersion < 2) {
      // Add pending_verifications table for version 2
      await db.execute('''
        CREATE TABLE pending_verifications(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          verification_id INTEGER,
          verification_type TEXT,
          face_photo TEXT,
          fingerprint_data TEXT,
          timestamp TEXT,
          synced INTEGER DEFAULT 0
        )
      ''');
      
      await db.execute('''
        CREATE INDEX idx_pending_verifications_synced ON pending_verifications(synced)
      ''');
    }
  }

  // ==========================================
  // PENDING CHECK-INS
  // ==========================================

  Future<int> insertPendingCheckIn(Map<String, dynamic> data) async {
    try {
      final db = await database;
      final id = await db.insert('pending_check_ins', {
        'face_photo': data['face_photo'],
        'fingerprint_data': data['fingerprint_data'],
        'timestamp': data['timestamp'] ?? DateTime.now().toIso8601String(),
        'beacon_id': data['beacon_id'],
        'synced': 0,
      });
      debugPrint('✅ Inserted pending check-in with ID: $id');
      return id;
    } catch (e) {
      debugPrint('❌ Error inserting pending check-in: $e');
      return -1;
    }
  }

  Future<List<Map<String, dynamic>>> getPendingCheckIns() async {
    try {
      final db = await database;
      return await db.query(
        'pending_check_ins',
        where: 'synced = ?',
        whereArgs: [0],
        orderBy: 'timestamp ASC',
      );
    } catch (e) {
      debugPrint('❌ Error getting pending check-ins: $e');
      return [];
    }
  }

  Future<int> markCheckInSynced(int id) async {
    try {
      final db = await database;
      final result = await db.update(
        'pending_check_ins',
        {'synced': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
      return result;
    } catch (e) {
      debugPrint('❌ Error marking check-in synced: $e');
      return -1;
    }
  }

  Future<int> deletePendingCheckIn(int id) async {
    try {
      final db = await database;
      final result = await db.delete(
        'pending_check_ins',
        where: 'id = ?',
        whereArgs: [id],
      );
      return result;
    } catch (e) {
      debugPrint('❌ Error deleting pending check-in: $e');
      return -1;
    }
  }

  Future<int> clearSyncedCheckIns() async {
    try {
      final db = await database;
      final result = await db.delete(
        'pending_check_ins',
        where: 'synced = ?',
        whereArgs: [1],
      );
      debugPrint('✅ Cleared $result synced check-ins');
      return result;
    } catch (e) {
      debugPrint('❌ Error clearing synced check-ins: $e');
      return -1;
    }
  }

  // ==========================================
  // PENDING CHECK-OUTS
  // ==========================================

  Future<int> insertPendingCheckOut(Map<String, dynamic> data) async {
    try {
      final db = await database;
      final id = await db.insert('pending_check_outs', {
        'face_photo': data['face_photo'],
        'fingerprint_data': data['fingerprint_data'],
        'timestamp': data['timestamp'] ?? DateTime.now().toIso8601String(),
        'synced': 0,
      });
      debugPrint('✅ Inserted pending check-out with ID: $id');
      return id;
    } catch (e) {
      debugPrint('❌ Error inserting pending check-out: $e');
      return -1;
    }
  }

  Future<List<Map<String, dynamic>>> getPendingCheckOuts() async {
    try {
      final db = await database;
      return await db.query(
        'pending_check_outs',
        where: 'synced = ?',
        whereArgs: [0],
        orderBy: 'timestamp ASC',
      );
    } catch (e) {
      debugPrint('❌ Error getting pending check-outs: $e');
      return [];
    }
  }

  Future<int> markCheckOutSynced(int id) async {
    try {
      final db = await database;
      final result = await db.update(
        'pending_check_outs',
        {'synced': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
      return result;
    } catch (e) {
      debugPrint('❌ Error marking check-out synced: $e');
      return -1;
    }
  }

  Future<int> deletePendingCheckOut(int id) async {
    try {
      final db = await database;
      final result = await db.delete(
        'pending_check_outs',
        where: 'id = ?',
        whereArgs: [id],
      );
      return result;
    } catch (e) {
      debugPrint('❌ Error deleting pending check-out: $e');
      return -1;
    }
  }

  Future<int> clearSyncedCheckOuts() async {
    try {
      final db = await database;
      final result = await db.delete(
        'pending_check_outs',
        where: 'synced = ?',
        whereArgs: [1],
      );
      debugPrint('✅ Cleared $result synced check-outs');
      return result;
    } catch (e) {
      debugPrint('❌ Error clearing synced check-outs: $e');
      return -1;
    }
  }

  // ==========================================
  // ✅ NEW: PENDING VERIFICATIONS
  // ==========================================

  Future<int> insertPendingVerification(Map<String, dynamic> data) async {
    try {
      final db = await database;
      final id = await db.insert('pending_verifications', {
        'verification_id': data['verification_id'],
        'verification_type': data['verification_type'],
        'face_photo': data['face_photo'],
        'fingerprint_data': data['fingerprint_data'],
        'timestamp': data['timestamp'] ?? DateTime.now().toIso8601String(),
        'synced': 0,
      });
      debugPrint('✅ Inserted pending verification with ID: $id');
      return id;
    } catch (e) {
      debugPrint('❌ Error inserting pending verification: $e');
      return -1;
    }
  }

  Future<List<Map<String, dynamic>>> getPendingVerifications() async {
    try {
      final db = await database;
      return await db.query(
        'pending_verifications',
        where: 'synced = ?',
        whereArgs: [0],
        orderBy: 'timestamp ASC',
      );
    } catch (e) {
      debugPrint('❌ Error getting pending verifications: $e');
      return [];
    }
  }

  Future<int> markVerificationSynced(int id) async {
    try {
      final db = await database;
      final result = await db.update(
        'pending_verifications',
        {'synced': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
      return result;
    } catch (e) {
      debugPrint('❌ Error marking verification synced: $e');
      return -1;
    }
  }

  Future<int> deletePendingVerification(int id) async {
    try {
      final db = await database;
      final result = await db.delete(
        'pending_verifications',
        where: 'id = ?',
        whereArgs: [id],
      );
      return result;
    } catch (e) {
      debugPrint('❌ Error deleting pending verification: $e');
      return -1;
    }
  }

  // ==========================================
  // PENDING LEAVE REQUESTS
  // ==========================================

  Future<int> insertPendingLeave(Map<String, dynamic> data) async {
    try {
      final db = await database;
      final id = await db.insert('pending_leave_requests', {
        'leave_type': data['leave_type'],
        'reason': data['reason'],
        'start_date': data['start_date'],
        'end_date': data['end_date'],
        'timestamp': data['timestamp'] ?? DateTime.now().toIso8601String(),
        'synced': 0,
      });
      debugPrint('✅ Inserted pending leave with ID: $id');
      return id;
    } catch (e) {
      debugPrint('❌ Error inserting pending leave: $e');
      return -1;
    }
  }

  Future<List<Map<String, dynamic>>> getPendingLeaves() async {
    try {
      final db = await database;
      return await db.query(
        'pending_leave_requests',
        where: 'synced = ?',
        whereArgs: [0],
        orderBy: 'timestamp ASC',
      );
    } catch (e) {
      debugPrint('❌ Error getting pending leaves: $e');
      return [];
    }
  }

  Future<int> markLeaveSynced(int id) async {
    try {
      final db = await database;
      final result = await db.update(
        'pending_leave_requests',
        {'synced': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
      return result;
    } catch (e) {
      debugPrint('❌ Error marking leave synced: $e');
      return -1;
    }
  }

  Future<int> deletePendingLeave(int id) async {
    try {
      final db = await database;
      final result = await db.delete(
        'pending_leave_requests',
        where: 'id = ?',
        whereArgs: [id],
      );
      return result;
    } catch (e) {
      debugPrint('❌ Error deleting pending leave: $e');
      return -1;
    }
  }

  // ==========================================
  // OFFLINE ATTENDANCE
  // ==========================================

  Future<int> insertOfflineAttendance(Map<String, dynamic> data) async {
    try {
      final db = await database;
      final id = await db.insert('offline_attendance', {
        'date': data['date'],
        'check_in': data['check_in'],
        'check_out': data['check_out'],
        'status': data['status'],
        'synced': 0,
      });
      debugPrint('✅ Inserted offline attendance with ID: $id');
      return id;
    } catch (e) {
      debugPrint('❌ Error inserting offline attendance: $e');
      return -1;
    }
  }

  Future<List<Map<String, dynamic>>> getOfflineAttendance() async {
    try {
      final db = await database;
      return await db.query('offline_attendance');
    } catch (e) {
      debugPrint('❌ Error getting offline attendance: $e');
      return [];
    }
  }

  // ==========================================
  // ✅ NEW: GET PENDING COUNTS
  // ==========================================

  Future<Map<String, int>> getPendingCounts() async {
    try {
      final db = await database;
      
      final checkIns = await db.query('pending_check_ins', where: 'synced = ?', whereArgs: [0]);
      final checkOuts = await db.query('pending_check_outs', where: 'synced = ?', whereArgs: [0]);
      final verifications = await db.query('pending_verifications', where: 'synced = ?', whereArgs: [0]);
      final leaves = await db.query('pending_leave_requests', where: 'synced = ?', whereArgs: [0]);
      
      return {
        'check_ins': checkIns.length,
        'check_outs': checkOuts.length,
        'verifications': verifications.length,
        'leaves': leaves.length,
        'total': checkIns.length + checkOuts.length + verifications.length + leaves.length,
      };
    } catch (e) {
      debugPrint('❌ Error getting pending counts: $e');
      return {'check_ins': 0, 'check_outs': 0, 'verifications': 0, 'leaves': 0, 'total': 0};
    }
  }

  Future<bool> hasPendingData() async {
    final counts = await getPendingCounts();
    return counts['total']! > 0;
  }

  // ==========================================
  // CLEANUP
  // ==========================================

  Future<void> deleteSyncedRecords() async {
    try {
      final db = await database;
      final checkIns = await db.delete('pending_check_ins', where: 'synced = ?', whereArgs: [1]);
      final checkOuts = await db.delete('pending_check_outs', where: 'synced = ?', whereArgs: [1]);
      final verifications = await db.delete('pending_verifications', where: 'synced = ?', whereArgs: [1]);
      final leaves = await db.delete('pending_leave_requests', where: 'synced = ?', whereArgs: [1]);
      
      debugPrint('✅ Cleaned up: $checkIns check-ins, $checkOuts check-outs, $verifications verifications, $leaves leaves');
    } catch (e) {
      debugPrint('❌ Error deleting synced records: $e');
    }
  }

  Future<void> clearAllPendingData() async {
    try {
      final db = await database;
      await db.delete('pending_check_ins');
      await db.delete('pending_check_outs');
      await db.delete('pending_verifications');
      await db.delete('pending_leave_requests');
      await db.delete('offline_attendance');
      debugPrint('✅ Cleared all pending data');
    } catch (e) {
      debugPrint('❌ Error clearing pending data: $e');
    }
  }

  // ==========================================
  // DATABASE CLOSE
  // ==========================================

  Future<void> close() async {
    try {
      if (_database != null) {
        await _database!.close();
        _database = null;
        debugPrint('✅ Database closed');
      }
    } catch (e) {
      debugPrint('❌ Error closing database: $e');
    }
  }
}