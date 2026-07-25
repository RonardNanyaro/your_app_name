import '../entities/beacon_entity.dart';

abstract class BluetoothRepository {
  Future<bool> isBluetoothEnabled();
  Future<bool> enableBluetooth();
  Future<bool> disableBluetooth();
  Stream<bool> onBluetoothStateChanged();
  Future<bool> hasLocationPermission();
  Future<bool> requestLocationPermission();
  Future<void> startScanning();
  Future<void> stopScanning();
  Stream<List<BeaconEntity>> onBeaconsScanned();
  Stream<BeaconEntity> onBeaconDetected();
  Future<List<OfficeBeacon>> getOfficeBeacons();
  Future<bool> isValidBeacon(String beaconId, int rssi);
  Future<bool> markAttendanceViaBeacon(String beaconId);
}
