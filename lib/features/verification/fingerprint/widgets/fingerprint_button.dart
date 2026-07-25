// lib/features/verification/fingerprint/presentation/widgets/fingerprint_button.dart
import 'package:flutter/material.dart';
import 'package:your_app_name/features/verification/fingerprint/services/fingerprint_service.dart';

class FingerprintButton extends StatefulWidget {
  final VoidCallback onSuccess;
  final VoidCallback? onFailure;
  final String purpose;
  final bool isLoading;
  final String buttonText;

  const FingerprintButton({
    super.key,
    required this.onSuccess,
    this.onFailure,
    required this.purpose,
    this.isLoading = false,
    this.buttonText = 'Verify with ',
  });

  @override
  State<FingerprintButton> createState() => _FingerprintButtonState();
}

class _FingerprintButtonState extends State<FingerprintButton> {
  final FingerprintService _service = FingerprintService();
  bool _isLoading = false;

  Future<void> _verifyFingerprint() async {
    setState(() => _isLoading = true);

    final isAvailable = await _service.isBiometricAvailable();
    if (!isAvailable) {
      _showError('Fingerprint not available on this device');
      setState(() => _isLoading = false);
      widget.onFailure?.call();
      return;
    }

    final authenticated = await _service.authenticate(
      reason: 'Please verify your identity to ${widget.purpose}',
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (authenticated) {
      final fingerprintData = _service.generateFingerprintHash();
      widget.onSuccess.call();
      Navigator.pop(context, fingerprintData);
    } else {
      widget.onFailure?.call();
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isProcessing = widget.isLoading || _isLoading;

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isProcessing ? null : _verifyFingerprint,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
        ),
        child: isProcessing
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.fingerprint, size: 24),
                  SizedBox(width: 12),
                  Text(
                    'Verify with ',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}