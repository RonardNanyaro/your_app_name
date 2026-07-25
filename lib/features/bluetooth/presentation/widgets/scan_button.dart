// lib/features/bluetooth/presentation/widgets/scan_button.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bluetooth_provider.dart';

class ScanButton extends StatelessWidget {
  final VoidCallback? onScanComplete;

  const ScanButton({super.key, this.onScanComplete});

  @override
  Widget build(BuildContext context) {
    return Consumer<BluetoothProvider>(
      builder: (context, provider, _) {
        return ElevatedButton.icon(
          onPressed: provider.isScanning 
              ? () => provider.stopScanning()
              : () => _startScan(provider, context),
          icon: Icon(
            provider.isScanning ? Icons.stop : Icons.bluetooth_searching,
          ),
          label: Text(
            provider.isScanning ? 'Stop Scanning' : 'Scan for Beacons',
          ),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            backgroundColor: provider.isScanning ? Colors.red : Colors.blue,
            foregroundColor: Colors.white,
          ),
        );
      },
    );
  }

  void _startScan(BluetoothProvider provider, BuildContext context) async {
    // ✅ FIXED: Pass context to startScanning
    await provider.startScanning(context);
    
    // If scanning didn't start (Bluetooth off), show message
    if (!provider.isScanning) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enable Bluetooth to scan for beacons'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return;
    }
    
    // Auto-stop and notify after 30 seconds
    Future.delayed(const Duration(seconds: 30), () {
      if (provider.isScanning) {
        provider.stopScanning();
        onScanComplete?.call();
      }
    });
  }
}