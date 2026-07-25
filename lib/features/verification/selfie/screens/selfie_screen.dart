// lib/features/verification/selfie/screens/selfie_screen.dart

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/camera_service.dart';
import '../widgets/face_detection_overlay.dart';

class SelfieScreen extends StatefulWidget {
  final String purpose;
  final String? beaconId;

  const SelfieScreen({
    super.key,
    required this.purpose,
    this.beaconId,
  });

  @override
  State<SelfieScreen> createState() => _SelfieScreenState();
}

class _SelfieScreenState extends State<SelfieScreen>
    with SingleTickerProviderStateMixin {
  late CameraService _cameraService;
  late AnimationController _animationController;
  bool _isTakingPicture = false;
  bool _isCameraReady = false;
  bool _faceDetected = false;
  bool _isFlashOn = false;
  bool _isFrontCamera = true;
  bool _isSwitchingCamera = false;

  @override
  void initState() {
    super.initState();
    _cameraService = CameraService();
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Camera permission is required'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      await _cameraService.initialize(
        useFrontCamera: _isFrontCamera,
      );
      
      if (mounted) {
        setState(() {
          _isCameraReady = _cameraService.isInitialized;
          debugPrint('📷 Camera ready: $_isCameraReady (Front: $_isFrontCamera)');
        });
      }

      _simulateFaceDetection();
    } catch (e) {
      debugPrint('❌ Camera initialization error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to initialize camera: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _simulateFaceDetection() {
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _faceDetected = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _cameraService.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _takeSelfie() async {
    if (!_isCameraReady || _isTakingPicture) return;

    setState(() {
      _isTakingPicture = true;
    });

    await Future.delayed(const Duration(milliseconds: 500));
    
    final imageBase64 = await _cameraService.takePicture(
      quality: 95,
    );

    if (mounted) {
      setState(() {
        _isTakingPicture = false;
      });

      if (imageBase64 != null && imageBase64.isNotEmpty && imageBase64.length > 1000) {
        debugPrint('✅ Selfie captured: ${imageBase64.length} bytes');
        Navigator.pop(context, {
          'success': true,
          'image': imageBase64,
          'beacon_id': widget.beaconId,
          'purpose': widget.purpose,
        });
      } else {
        debugPrint('❌ Failed to capture image - invalid data');
        _showErrorDialog('Failed to capture image. Please try again.');
      }
    }
  }

  Future<void> _toggleFlash() async {
    try {
      _isFlashOn = !_isFlashOn;
      await _cameraService.toggleFlash(_isFlashOn);
      setState(() {});
    } catch (e) {
      debugPrint('❌ Flash toggle error: $e');
    }
  }

  // ✅ Switch between front and back camera with proper reinitialization
  Future<void> _switchCamera() async {
    if (_isSwitchingCamera || !_isCameraReady) return;
    
    setState(() {
      _isSwitchingCamera = true;
      _isCameraReady = false;
      _faceDetected = false;
      _isFrontCamera = !_isFrontCamera;
    });

    try {
      // Dispose old camera
      _cameraService.dispose();
      
      // Initialize with new camera
      await _cameraService.initialize(
        useFrontCamera: _isFrontCamera,
      );
      
      if (mounted) {
        setState(() {
          _isCameraReady = _cameraService.isInitialized;
          _isSwitchingCamera = false;
          debugPrint('📷 Switched to ${_isFrontCamera ? "Front" : "Back"} camera');
        });
        
        _simulateFaceDetection();
      }
    } catch (e) {
      debugPrint('❌ Camera switch error: $e');
      if (mounted) {
        setState(() {
          _isSwitchingCamera = false;
          _isCameraReady = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to switch camera: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _takeSelfie();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _cameraService.controller;
    final isInitialized = _cameraService.isInitialized;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.purpose.capitalize()} Selfie'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(
              _isFlashOn ? Icons.flash_on : Icons.flash_off,
              color: Colors.white,
            ),
            onPressed: _toggleFlash,
          ),
        ],
      ),
      body: Container(
        color: Colors.black,
        child: Stack(
          children: [
            // ✅ Camera Preview
            Positioned.fill(
              child: isInitialized && controller != null
                  ? CameraPreview(controller)
                  : const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            color: Colors.white,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Initializing camera...',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
            ),
            
            // ✅ Face Detection Overlay
            Center(
              child: FaceDetectionOverlay(
                isDetecting: _faceDetected,
              ),
            ),
            
            // ✅ Instructions at top
            Positioned(
              top: 100,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Position your face in the circle',
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '📸 Make sure your face is well-lit and clearly visible',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      if (_faceDetected)
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle, color: Colors.green, size: 16),
                              SizedBox(width: 4),
                              Text(
                                'Face detected!',
                                style: TextStyle(color: Colors.green, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      if (_isSwitchingCamera)
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Switching camera...',
                                style: TextStyle(color: Colors.white, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            
            // ✅ Camera indicator (Front/Back)
            Positioned(
              top: 180,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isFrontCamera ? Icons.person : Icons.camera_rear,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _isFrontCamera ? 'Front' : 'Back',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),

            // ✅ Bottom Controls
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  // ✅ Capture Button
                  GestureDetector(
                    onTap: (_faceDetected && !_isSwitchingCamera) ? _takeSelfie : null,
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: (_faceDetected && !_isSwitchingCamera) 
                            ? Colors.white 
                            : Colors.grey.shade400,
                        border: Border.all(
                          color: (_faceDetected && !_isSwitchingCamera) 
                              ? Colors.white 
                              : Colors.grey.shade400,
                          width: 4,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: _isTakingPicture
                          ? const Center(
                              child: SizedBox(
                                width: 30,
                                height: 30,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.blue,
                                ),
                              ),
                            )
                          : Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: (_faceDetected && !_isSwitchingCamera) 
                                    ? Colors.white 
                                    : Colors.grey.shade400,
                              ),
                            ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // ✅ Bottom Row: Switch Camera + Cancel
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // ✅ Switch Camera Button (Front/Back toggle)
                      IconButton(
                        onPressed: _isCameraReady && !_isSwitchingCamera 
                            ? _switchCamera 
                            : null,
                        icon: Icon(
                          _isFrontCamera 
                              ? Icons.camera_rear 
                              : Icons.camera_front,
                          color: _isCameraReady && !_isSwitchingCamera 
                              ? Colors.white 
                              : Colors.grey,
                          size: 30,
                        ),
                        tooltip: _isFrontCamera ? 'Switch to Back Camera' : 'Switch to Front Camera',
                      ),
                      
                      const SizedBox(width: 40),
                      
                      // ✅ Cancel Button
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context, {'success': false});
                        },
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}