class BeaconModel {
  final String deviceId;
  final String? localName;
  final int rssi;
  final int? txPower;
  final bool isConnectable;

  BeaconModel({
    required this.deviceId,
    this.localName,
    required this.rssi,
    this.txPower,
    this.isConnectable = false,
  });

  factory BeaconModel.fromJson(Map<String, dynamic> json) {
    return BeaconModel(
      deviceId: json['device_id'] ?? '',
      localName: json['local_name'],
      rssi: json['rssi'] ?? 0,
      txPower: json['tx_power'],
      isConnectable: json['is_connectable'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      'local_name': localName,
      'rssi': rssi,
      'tx_power': txPower,
      'is_connectable': isConnectable,
    };
  }
}