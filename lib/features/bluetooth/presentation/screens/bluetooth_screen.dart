// lib/features/bluetooth/presentation/screens/bluetooth_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bluetooth_provider.dart';
import '../widgets/bluetooth_status_widget.dart';

class BluetoothScreen extends StatelessWidget {
  const BluetoothScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BluetoothProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bluetooth Attendance'),
        elevation: 0,
        actions: [
          if (provider.isScanning)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // ✅ FIXED: Pass context to startScanning
          await provider.startScanning(context);
          await Future.delayed(const Duration(seconds: 30));
          await provider.stopScanning();
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BluetoothStatusWidget(),
              const SizedBox(height: 24),

              if (!provider.isScanning && provider.detectedBeacon == null)
                _buildInstructions(),
              
              // Scan button
              Center(
                child: ElevatedButton(
                  onPressed: provider.isScanning 
                      ? null 
                      : () async {
                          // ✅ FIXED: Pass context to startScanning
                          await provider.startScanning(context);
                          await Future.delayed(const Duration(seconds: 30));
                          await provider.stopScanning();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Scan completed'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(200, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: provider.isScanning
                      ? const CircularProgressIndicator(strokeWidth: 2)
                      : const Text('Scan for Beacons'),
                ),
              ),
              const SizedBox(height: 24),
              
              if (provider.detectedBeacon != null)
                _buildDetectedBeacon(provider, context),
              
              if (provider.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error, color: Colors.red),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            provider.errorMessage!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 16),
                          onPressed: () => provider.clearDetectedBeacon(),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(Icons.info, color: Colors.blue, size: 40),
          const SizedBox(height: 12),
          const Text(
            'How to use Bluetooth Attendance',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          _buildInstructionStep('1', 'Enable Bluetooth', 'Turn on Bluetooth on your device'),
          _buildInstructionStep('2', 'Grant Permission', 'Allow location permission for scanning'),
          _buildInstructionStep('3', 'Scan', 'Tap scan button to find nearby beacons'),
          _buildInstructionStep('4', 'Check-in', 'Approach an office beacon to auto check-in'),
        ],
      ),
    );
  }

  Widget _buildInstructionStep(String number, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: Colors.blue,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(description, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetectedBeacon(BluetoothProvider provider, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.wifi, color: Colors.green),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Beacon Detected: ${provider.detectedBeacon}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Auto check-in will happen when you approach the beacon.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // ✅ Trigger auto check-in manually
                    provider.testManualCheckIn(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: const Text('Check-in Now'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => provider.clearDetectedBeacon(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}