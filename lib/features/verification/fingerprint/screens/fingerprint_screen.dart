// lib/features/verification/fingerprint/screens/fingerprint_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/fingerprint_service.dart';
import '/../features/attendance/presentation/providers/attendance_provider.dart';
class FingerprintScreen extends StatefulWidget {
  final String purpose;
  final String? beaconId;  // ✅ Optional

  const FingerprintScreen({
    super.key,
    required this.purpose,
    this.beaconId,
  });

  @override
  State<FingerprintScreen> createState() => _FingerprintScreenState();
}

class _FingerprintScreenState extends State<FingerprintScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  
  bool _isVerifying = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _handleVerificationSuccess(String fingerprintData) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    try {
      final attendanceProvider = context.read<AttendanceProvider>();
      attendanceProvider.setFingerprintData(fingerprintData);
      
      debugPrint('✅ Fingerprint hash generated (length: ${fingerprintData.length})');

      if (mounted) {
        // ✅ Return fingerprint data to previous screen
        Navigator.pop(context, fingerprintData);
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Error: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _startVerification() async {
    if (_isVerifying || _isProcessing) return;
    
    setState(() => _isVerifying = true);

    final service = FingerprintService();
    
    try {
      final authenticated = await service.authenticate(
        reason: 'Please verify your identity for ${widget.purpose}',
      );

      if (!mounted) return;

      setState(() => _isVerifying = false);

      if (authenticated) {
        final fingerprintData = await service.generateFingerprintHash();
        await service.storeFingerprintHash(fingerprintData);
        await _handleVerificationSuccess(fingerprintData);
      } else {
        _showSnackBar('Fingerprint verification failed');
        if (mounted) Navigator.pop(context, null);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isVerifying = false);
        _showSnackBar('Error: ${e.toString()}');
        Navigator.pop(context, null);
      }
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.error, color: Colors.red, size: 32),
            SizedBox(width: 12),
            Text(
              'Error',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, null);
            },
            style: TextButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.purpose == 'check_in' ? 'Check-in Verification' :
          widget.purpose == 'check_out' ? 'Check-out Verification' :
          '${widget.purpose.toUpperCase()} Verification',
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context, null),
        ),
      ),
      body: Container(
        color: Colors.black,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildFingerprintIcon(),
              const SizedBox(height: 40),
              _buildTitle(),
              const SizedBox(height: 12),
              _buildSubtitle(),
              const SizedBox(height: 40),
              if (_isVerifying) _buildLoadingIndicator(),
              const Spacer(),
              _buildVerifyButton(),
              const SizedBox(height: 16),
              _buildCancelButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFingerprintIcon() {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _isVerifying
                    ? [Colors.blue.shade300, Colors.blue.shade700]
                    : [Colors.indigo.shade300, Colors.indigo.shade700],
              ),
              boxShadow: [
                BoxShadow(
                  color: (_isVerifying ? Colors.blue : Colors.indigo)
                      .withAlpha(75),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: const Icon(
              Icons.fingerprint,
              size: 80,
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }

  Widget _buildTitle() {
    return Text(
      _isVerifying ? 'Scanning...' : 'Fingerprint Verification',
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  Widget _buildSubtitle() {
    return Text(
      _isVerifying
          ? 'Please hold your finger on the sensor'
          : 'Place your finger on the sensor',
      style: TextStyle(
        fontSize: 16,
        color: Colors.grey.shade400,
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.blue.withAlpha(50),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.withAlpha(75)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.blue,
            ),
          ),
          SizedBox(width: 12),
          Text(
            'Verifying fingerprint...',
            style: TextStyle(color: Colors.blue),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifyButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: (_isVerifying || _isProcessing) ? null : _startVerification,
        style: ElevatedButton.styleFrom(
          backgroundColor: _isVerifying ? Colors.grey : Colors.indigo,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
        ),
        child: _isVerifying
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Text(
                'Verify Fingerprint',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Widget _buildCancelButton() {
    return TextButton(
      onPressed: () => Navigator.pop(context, null),
      child: const Text(
        'Cancel',
        style: TextStyle(color: Colors.grey),
      ),
    );
  }
}