import 'package:flutter/material.dart';

class BeaconEntity {
  final String id;
  final String name;
  final int rssi;
  final int? txPower;
  final double? distance;
  final bool isConnectable;
  final DateTime lastSeen;

  BeaconEntity({
    required this.id,
    required this.name,
    required this.rssi,
    this.txPower,
    this.distance,
    this.isConnectable = false,
    required this.lastSeen,
  });

  String get signalQuality {
    if (rssi > -50) return 'Excellent';
    if (rssi > -60) return 'Good';
    if (rssi > -70) return 'Fair';
    if (rssi > -80) return 'Weak';
    return 'Poor';
  }

  Color get signalColor {
    if (rssi > -50) return Colors.green;
    if (rssi > -60) return Colors.lightGreen;
    if (rssi > -70) return Colors.yellow;
    if (rssi > -80) return Colors.orange;
    return Colors.red;
  }
}

class OfficeBeacon {
  final String id;
  final String name;
  final String location;
  final int rssiThreshold;

  OfficeBeacon({
    required this.id,
    required this.name,
    required this.location,
    this.rssiThreshold = -70,
  });
}
