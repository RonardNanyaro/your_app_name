// lib/features/bluetooth/data/datasources/bluetooth_datasource.dart
import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter/foundation.dart';

class BluetoothDataSource {
  List<String> _allowedBeacons = [];
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamController<ScanResult>? _controller;
  
  void updateAllowedBeacons(List<String> beacons) {
    _allowedBeacons = beacons;
    debugPrint('📋 Updated allowed beacons: $_allowedBeacons');
  }
  
  List<String> getAllowedBeacons() => _allowedBeacons;
  
  Future<bool> isEnabled() async {
    final adapterState = await FlutterBluePlus.adapterState.first;
    debugPrint('📶 Bluetooth state: $adapterState');
    return adapterState == BluetoothAdapterState.on;
  }

  Stream<BluetoothAdapterState> get stateStream => FlutterBluePlus.adapterState;

  Stream<List<ScanResult>> get scanResults => FlutterBluePlus.scanResults;

  Future<void> startScan({Duration duration = const Duration(seconds: 35)}) async {
    debugPrint('🔍 Starting BLE scan for ${duration.inSeconds} seconds...');
    await FlutterBluePlus.startScan(timeout: duration);
  }

  Future<void> stopScan() async {
    debugPrint('🛑 Stopping BLE scan...');
    await FlutterBluePlus.stopScan();
    _controller?.close();
    _controller = null;
    await _scanSubscription?.cancel();
    _scanSubscription = null;
  }

  Stream<ScanResult> get officeBeaconDetected {
    _controller = StreamController<ScanResult>.broadcast();
    
    _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
      debugPrint('📡 Received ${results.length} scan results');
      for (var result in results) {
        if (!_controller!.isClosed) {
          _controller!.add(result);
        }
      }
    }, onError: (error) {
      debugPrint('❌ Scan error: $error');
      if (!_controller!.isClosed) {
        _controller!.addError(error);
      }
    });
    
    return _controller!.stream.where((result) {
      final deviceName = result.device.platformName;
      final deviceId = result.device.remoteId.toString();
      final rssi = result.rssi;
      
      debugPrint('📡 Found: "$deviceName" (RSSI: $rssi, ID: $deviceId)');
      
      if (deviceName.contains("Office") || 
          deviceName.contains("ESP32") ||
          deviceName.contains("Beacon")) {
        debugPrint('🟢 ESP32 FOUND by name!');
        return true;
      }
      
      if (deviceId.contains("E2C56DB5") || 
          deviceId.contains("a4:f0:0f") ||
          deviceId.contains("E2:C5:6D:B5")) {
        debugPrint('🟢 ESP32 FOUND by ID! (MAC: $deviceId)');
        return true;
      }
      
      for (var allowed in _allowedBeacons) {
        if (deviceName.contains(allowed) || deviceId.contains(allowed)) {
          debugPrint('🟢 Allowed beacon found: $allowed');
          return true;
        }
      }
      
      return false;
    });
  }
  
  String getBeaconId(ScanResult result) {
    final advertisementData = result.advertisementData;
    final manufacturerData = advertisementData.manufacturerData;
    final serviceUuids = advertisementData.serviceUuids;
    
    for (var uuid in serviceUuids) {
      final uuidStr = uuid.toString();
      if (uuidStr.isNotEmpty) {
        return uuidStr;
      }
    }
    
    for (var entry in manufacturerData.entries) {
      final data = entry.value;
      if (data.length >= 20) {
        final uuidBytes = data.sublist(4, 20);
        final uuidStr = _bytesToUuid(uuidBytes);
        if (uuidStr.isNotEmpty) {
          return uuidStr;
        }
      }
    }
    
    return result.device.platformName.isNotEmpty 
        ? result.device.platformName 
        : result.device.remoteId.toString();
  }
  
  String _bytesToUuid(List<int> bytes) {
    if (bytes.length != 16) return '';
    
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20, 32)}';
  }
}