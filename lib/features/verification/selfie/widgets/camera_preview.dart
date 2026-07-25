import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../services/camera_service.dart';
import '../widgets/face_detection_overlay.dart';

class SelfieScreen extends StatefulWidget {
  final String purpose;

  const SelfieScreen({
    super.key,
    required this.purpose,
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
  // ✅ FIXED: _faceDetected needs to be mutable since it changes
  bool _faceDetected = false;

  @override
  void initState() {
    super.initState();
    _cameraService = CameraService();
    
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    // Simulate face detection after 2 seconds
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
    
    final imageBase64 = await _cameraService.takePicture();

    if (mounted) {
      setState(() {
        _isTakingPicture = false;
      });

      if (imageBase64 != null) {
        Navigator.pop(context, imageBase64);
      } else {
        _showErrorDialog('Failed to capture image');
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
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _cameraService.controller;
    final isInitialized = _cameraService.isInitialized;

    if (isInitialized && !_isCameraReady) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _isCameraReady = true;
          });
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.purpose} Selfie'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Container(
        color: Colors.black,
        child: Stack(
          children: [
            Positioned.fill(
              child: isInitialized && controller != null
                  ? CameraPreview(controller)
                  : const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    ),
            ),

            // Face Detection Overlay
            Center(
              child: FaceDetectionOverlay(
                isDetecting: _faceDetected,
              ),
            ),

            // Instructions
            Positioned(
              top: 100,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Position your face in the circle',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),

            // Bottom Controls
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _takeSelfie,
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.white,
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
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  IconButton(
                    onPressed: () {
                      _cameraService.switchCamera();
                      setState(() {
                        _isCameraReady = false;
                        _faceDetected = false;
                      });
                      Future.delayed(const Duration(milliseconds: 500), () {
                        if (mounted) {
                          setState(() {
                            _isCameraReady = _cameraService.isInitialized;
                          });
                          // Simulate face detection after switch
                          Future.delayed(const Duration(seconds: 2), () {
                            if (mounted) {
                              setState(() {
                                _faceDetected = true;
                              });
                            }
                          });
                        }
                      });
                    },
                    icon: const Icon(Icons.switch_camera, color: Colors.white, size: 30),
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