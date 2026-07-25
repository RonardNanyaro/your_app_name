// lib/features/bluetooth/data/repositories/bluetooth_repository_impl.dart
import 'dart:math';
import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import '../../domain/entities/beacon_entity.dart';
import '../../domain/repositories/bluetooth_repository.dart';
import '../datasources/bluetooth_datasource.dart';

class BluetoothRepositoryImpl implements BluetoothRepository {
  final BluetoothDataSource _dataSource;
  final List<BeaconEntity> _detectedBeacons = [];
  Timer? _scanTimer;
  bool _isScanning = false;

  BluetoothRepositoryImpl(this._dataSource);

  @override
  Future<bool> isBluetoothEnabled() async {
    return await _dataSource.isEnabled();
  }

  @override
  Future<bool> enableBluetooth() async {
    return await _dataSource.isEnabled();
  }

  @override
  Future<bool> disableBluetooth() async {
    return !await _dataSource.isEnabled();
  }

  @override
  Stream<bool> onBluetoothStateChanged() {
    return _dataSource.stateStream.map((state) => state == BluetoothAdapterState.on);
  }

  @override
  Future<bool> hasLocationPermission() async {
    final status = await Permission.location.status;
    return status.isGranted;
  }

  @override
  Future<bool> requestLocationPermission() async {
    final status = await Permission.location.request();
    return status.isGranted;
  }

  @override
  Future<void> startScanning() async {
    if (_isScanning) return;
    
    _isScanning = true;
    _detectedBeacons.clear();
    
    _dataSource.scanResults.listen((results) {
      for (var result in results) {
        _updateBeacon(result);
      }
    });
    
    await _dataSource.startScan(duration: const Duration(seconds: 30));
    
    _scanTimer = Timer(const Duration(seconds: 30), () {
      stopScanning();
    });
  }

  @override
  Future<void> stopScanning() async {
    if (!_isScanning) return;
    
    _isScanning = false;
    _scanTimer?.cancel();
    await _dataSource.stopScan();
  }

  @override
  Stream<List<BeaconEntity>> onBeaconsScanned() {
    return Stream.periodic(const Duration(milliseconds: 500), (_) {
      return List.from(_detectedBeacons);
    });
  }

  @override
  Stream<BeaconEntity> onBeaconDetected() {
    return Stream.periodic(const Duration(milliseconds: 500), (_) {
      if (_detectedBeacons.isNotEmpty) {
        return _detectedBeacons.reduce((a, b) => a.rssi > b.rssi ? a : b);
      }
      return null;
    }).where((beacon) => beacon != null).cast();
  }

  void _updateBeacon(ScanResult result) {
    final existingIndex = _detectedBeacons.indexWhere(
      (b) => b.id == result.device.remoteId.toString()
    );
    
    final beacon = BeaconEntity(
      id: result.device.remoteId.toString(),
      name: result.device.platformName.isNotEmpty ? result.device.platformName : 'Unknown Device',
      rssi: result.rssi,
      txPower: null,
      distance: _calculateDistance(result.rssi, -59),
      isConnectable: false,
      lastSeen: DateTime.now(),
    );
    
    if (existingIndex != -1) {
      _detectedBeacons[existingIndex] = beacon;
    } else {
      _detectedBeacons.add(beacon);
    }
    
    _detectedBeacons.sort((a, b) => b.rssi.compareTo(a.rssi));
    
    if (_detectedBeacons.length > 20) {
      _detectedBeacons.removeRange(20, _detectedBeacons.length);
    }
  }

  double _calculateDistance(int rssi, int txPower) {
    if (rssi == 0) return -1.0;
    
    double ratio = rssi / txPower;
    if (ratio < 1.0) {
      return pow(ratio, 10).toDouble();
    } else {
      return (0.89976) * pow(ratio, 7.7095) + 0.111;
    }
  }

  @override
  Future<List<OfficeBeacon>> getOfficeBeacons() async {
    try {
      final allowedBeacons = _dataSource.getAllowedBeacons();
      
      if (allowedBeacons.isEmpty) {
        return [
          OfficeBeacon(id: 'E2C56DB5-DFFB-48D2-B060-D0F5A71096E0', name: 'Office Beacon 001', location: 'Office', rssiThreshold: -70),
          OfficeBeacon(id: 'OFFICE_BEACON_001', name: 'Main Entrance', location: 'Main Door', rssiThreshold: -70),
          OfficeBeacon(id: 'OFFICE_BEACON_002', name: 'Back Entrance', location: 'Back Door', rssiThreshold: -70),
          OfficeBeacon(id: 'HR_BEACON_MAIN', name: 'HR Department', location: 'HR Office', rssiThreshold: -65),
        ];
      }
      
      return allowedBeacons.map((id) {
        String name = id;
        if (id == 'E2C56DB5-DFFB-48D2-B060-D0F5A71096E0') {
          name = 'Office Beacon 001';
        }
        return OfficeBeacon(
          id: id,
          name: name,
          location: 'Office',
          rssiThreshold: -70,
        );
      }).toList();
      
    } catch (e) {
      debugPrint('❌ Error getting office beacons: $e');
      return [];
    }
  }

  @override
  Future<bool> isValidBeacon(String beaconId, int rssi) async {
    final beacons = await getOfficeBeacons();
    final beacon = beacons.firstWhere(
      (b) => b.id == beaconId,
      orElse: () => OfficeBeacon(id: '', name: '', location: ''),
    );
    
    if (beacon.id.isEmpty) return false;
    return rssi >= beacon.rssiThreshold;
  }

  @override
  Future<bool> markAttendanceViaBeacon(String beaconId) async {
    final beacons = await getOfficeBeacons();
    final isValid = beacons.any((b) => b.id == beaconId);
    return isValid;
  }
}