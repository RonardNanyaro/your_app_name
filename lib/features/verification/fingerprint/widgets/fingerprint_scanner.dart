// lib/features/verification/fingerprint/widgets/fingerprint_scanner.dart
import 'package:flutter/material.dart';
import '../services/fingerprint_service.dart';  

class FingerprintScanner {
  static final FingerprintService _service = FingerprintService();

  static Future<String?> scan({
    required BuildContext context,
    String reason = 'Verify your identity',
  }) async {
    final isAvailable = await _service.isBiometricAvailable();
    if (!isAvailable) {
      if (context.mounted) {
        _showError(context, 'Fingerprint not available on this device');
      }
      return null;
    }

    final authenticated = await _service.authenticate(reason: reason);
    if (!authenticated) {
      if (context.mounted) {
        _showError(context, 'Fingerprint verification failed');
      }
      return null;
    }

    return _service.generateFingerprintHash();
  }

  static void _showError(BuildContext context, String message) {
    if (!context.mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}