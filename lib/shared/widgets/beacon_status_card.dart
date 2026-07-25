import 'package:flutter/material.dart';

class BeaconStatusCard extends StatelessWidget {
  final bool isBeaconDetected;
  final String? beaconName;
  final int? signalStrength;
  final VoidCallback? onCheckIn;

  const BeaconStatusCard({
    super.key,
    required this.isBeaconDetected,
    this.beaconName,
    this.signalStrength,
    this.onCheckIn,
  });

  @override
  Widget build(BuildContext context) {
    if (!isBeaconDetected) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Row(
          children: [
            Icon(Icons.bluetooth_disabled, color: Colors.grey),
            SizedBox(width: 12),
            Expanded(
              child: Text('Scanning for office beacons...'),
            ),
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on, color: Colors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  beaconName ?? 'Office Beacon Detected',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                if (signalStrength != null)
                  Text(
                    'Signal: ${_getSignalQuality(signalStrength!)}',
                    style: TextStyle(fontSize: 12, color: Colors.green.shade700),
                  ),
              ],
            ),
          ),
          if (onCheckIn != null)
            ElevatedButton(
              onPressed: onCheckIn,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Check In'),
            ),
        ],
      ),
    );
  }

  String _getSignalQuality(int rssi) {
    if (rssi > -50) return 'Excellent';
    if (rssi > -60) return 'Good';
    if (rssi > -70) return 'Fair';
    if (rssi > -80) return 'Weak';
    return 'Poor';
  }
}