// lib/features/verification/verification/screens/verification_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:your_app_name/features/verification/selfie/screens/selfie_screen.dart';
import 'package:your_app_name/features/verification/fingerprint/screens/fingerprint_screen.dart';
import '/../core/theme/app_colors.dart';
import '/../features/attendance/presentation/providers/attendance_provider.dart';

class VerificationScreen extends StatefulWidget {
  final int verificationId;
  final String verificationType;
  final String scheduledTime;

  const VerificationScreen({
    super.key,
    required this.verificationId,
    required this.verificationType,
    required this.scheduledTime,
  });

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  int _timeLeft = 900; // 15 minutes in seconds
  Timer? _timer;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft <= 0) {
        _timer?.cancel();
        _handleTimeout();
      } else {
        setState(() {
          _timeLeft--;
        });
      }
    });
  }

  void _handleTimeout() {
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text('⏰ Verification Timeout'),
          content: const Text('You missed the verification window. This will be logged as missed.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                // ✅ Return to previous screen with error
                Navigator.pop(context, {'success': false, 'error': 'Timeout'});
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  String _formatTimeLeft() {
    final minutes = (_timeLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_timeLeft % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _handleVerification() async {
    if (_isSubmitting) return;
    
    try {
      _isSubmitting = true;
      setState(() {});

      dynamic result;

      if (widget.verificationType == 'face') {
        result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const SelfieScreen(
              purpose: 'verification',
              beaconId: null,
            ),
          ),
        );
      } else {
        result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const FingerprintScreen(
              purpose: 'verification',
            ),
          ),
        );
      }

      if (!mounted) return;

      // ✅ Handle result based on verification type
      if (result != null) {
        String? facePhoto;
        String? fingerprintData;

        if (widget.verificationType == 'face' && result is Map) {
          facePhoto = result['image'] as String?;
        } else if (widget.verificationType == 'fingerprint' && result is String) {
          fingerprintData = result;
        }

        if (facePhoto != null || fingerprintData != null) {
          // ✅ Submit verification to backend
          await _submitVerification(facePhoto, fingerprintData);
        } else {
          _showResultDialog(false, 'Verification data missing. Please try again.');
        }
      } else {
        _showResultDialog(false, 'Verification cancelled or failed');
      }
    } catch (e) {
      if (mounted) {
        _showResultDialog(false, 'Error: ${e.toString()}');
      }
    } finally {
      _isSubmitting = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _submitVerification(String? facePhoto, String? fingerprintData) async {
    try {
      final provider = context.read<AttendanceProvider>();

      final result = await provider.submitVerification(
        verificationId: widget.verificationId,
        verificationType: widget.verificationType,
        facePhoto: facePhoto,
        fingerprintData: fingerprintData,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        _showResultDialog(true, '✅ ${widget.verificationType.title} verification completed!');
      } else {
        _showResultDialog(false, result['error'] ?? 'Verification failed');
      }
    } catch (e) {
      if (mounted) {
        _showResultDialog(false, 'Error: ${e.toString()}');
      }
    }
  }

  void _showResultDialog(bool success, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              success ? Icons.check_circle : Icons.error,
              color: success ? AppColors.success : AppColors.danger,
              size: 32,
            ),
            const SizedBox(width: 12),
            Text(
              success ? 'Success ✅' : 'Failed ❌',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // ✅ Return result to previous screen
              Navigator.pop(context, {'success': success});
            },
            style: TextButton.styleFrom(
              backgroundColor: success ? AppColors.success : AppColors.danger,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(success ? 'Continue' : 'Try Again'),
          ),
        ],
      ),
    );
  }

  bool get _isFace => widget.verificationType == 'face';

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        appBar: AppBar(
          title: const Text('Verification'),
          automaticallyImplyLeading: false,
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 8),

                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.warningBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Random check',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.warning,
                    ),
                  ),
                ),

                const Spacer(),

                Icon(
                  _isFace ? Icons.face_retouching_natural : Icons.fingerprint,
                  size: 56,
                  color: AppColors.accent,
                ),
                const SizedBox(height: 14),
                const Text(
                  'Verify it\'s you',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 6),
                Text(
                  _isFace
                      ? 'Take a quick selfie to confirm your attendance'
                      : 'Scan your fingerprint to confirm your attendance',
                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 24),

                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.borderStrong, width: 2),
                  ),
                  child: Icon(
                    _isFace ? Icons.camera_alt_outlined : Icons.fingerprint,
                    size: 28,
                    color: AppColors.textMuted,
                  ),
                ),

                const Spacer(),

                Text(
                  _formatTimeLeft(),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'monospace',
                    color: AppColors.textPrimary,
                  ),
                ),
                const Text(
                  'time remaining',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),

                const SizedBox(height: 24),

                if (_isSubmitting)
                  const Column(
                    children: [
                      CircularProgressIndicator(color: AppColors.accent),
                      SizedBox(height: 12),
                      Text(
                        'Submitting verification...',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _handleVerification,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Start verification',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ✅ Extension for title case
extension StringExtension on String {
  String get title => '${this[0].toUpperCase()}${substring(1)}';
}