// lib/features/bluetooth/presentation/widgets/bluetooth_status_widget.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bluetooth_provider.dart';

class BluetoothStatusWidget extends StatelessWidget {
  const BluetoothStatusWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BluetoothProvider>(
      builder: (context, provider, _) {
        // Use isScanning and detectedBeacon to determine status
        final bool isEnabled = provider.isScanning || provider.detectedBeacon != null;
        
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isEnabled 
                ? Colors.green.shade50 
                : Colors.red.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                isEnabled ? Icons.bluetooth : Icons.bluetooth_disabled,
                color: isEnabled ? Colors.green : Colors.red,
                size: 32,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEnabled ? 'Bluetooth On' : 'Bluetooth Off',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isEnabled ? Colors.green : Colors.red,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isEnabled 
                          ? 'Ready to scan for beacons' 
                          : 'Please enable Bluetooth to continue',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isEnabled)
                ElevatedButton(
                  onPressed: provider.isScanning ? null : () async {
                    // ✅ FIXED: Pass context to startScanning
                    await provider.startScanning(context);
                    // If still not scanning after 2 seconds, show error
                    Future.delayed(const Duration(seconds: 2), () {
                      if (!provider.isScanning && provider.errorMessage == null) {
                        // Show a message to enable Bluetooth manually
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please enable Bluetooth manually in settings'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        }
                      }
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Enable'),
                ),
            ],
          ),
        );
      },
    );
  }
}