// lib/features/verification/selfie/services/camera_service.dart

import 'dart:io';
import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

class CameraService {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isFlashOn = false;
  CameraLensDirection _currentLensDirection = CameraLensDirection.back;

  CameraController? get controller => _controller;
  List<CameraDescription>? get cameras => _cameras;
  bool get isInitialized => _controller != null && _controller!.value.isInitialized;
  
  // ✅ Get current camera direction
  CameraLensDirection get currentLensDirection => _currentLensDirection;
  bool get isFrontCamera => _currentLensDirection == CameraLensDirection.front;
  bool get isBackCamera => _currentLensDirection == CameraLensDirection.back;

  // ✅ Initialize with optional front camera preference
  Future<void> initialize({bool useFrontCamera = false}) async {
    try {
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        throw Exception('No cameras available');
      }

      // ✅ Select camera based on preference
      CameraDescription selectedCamera;
      
      if (useFrontCamera) {
        // Try to find front camera
        final frontCameras = _cameras!
            .where((camera) => camera.lensDirection == CameraLensDirection.front)
            .toList();
        
        if (frontCameras.isNotEmpty) {
          selectedCamera = frontCameras.first;
          _currentLensDirection = CameraLensDirection.front;
        } else {
          // Fallback to back camera if no front camera
          selectedCamera = _cameras!.first;
          _currentLensDirection = selectedCamera.lensDirection;
        }
      } else {
        // Try to find back camera
        final backCameras = _cameras!
            .where((camera) => camera.lensDirection == CameraLensDirection.back)
            .toList();
        
        if (backCameras.isNotEmpty) {
          selectedCamera = backCameras.first;
          _currentLensDirection = CameraLensDirection.back;
        } else {
          // Fallback to first camera
          selectedCamera = _cameras!.first;
          _currentLensDirection = selectedCamera.lensDirection;
        }
      }
      
      _controller = CameraController(
        selectedCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      
      await _controller!.initialize();
      debugPrint('✅ Camera initialized successfully');
      debugPrint('📷 Camera: ${selectedCamera.name} (${selectedCamera.lensDirection})');
      debugPrint('📷 Camera resolution: ${_controller!.value.previewSize}');
      
    } on PlatformException catch (e) {
      debugPrint('❌ Camera platform error: $e');
      rethrow;
    } catch (e) {
      debugPrint('❌ Camera initialization error: $e');
      rethrow;
    }
  }

  // ✅ Switch between front and back camera
  Future<void> switchCamera() async {
    if (_cameras == null || _cameras!.length < 2) {
      debugPrint('⚠️ Cannot switch camera: only one camera available');
      return;
    }
    
    try {
      // Determine next camera direction
      final nextDirection = _currentLensDirection == CameraLensDirection.front
          ? CameraLensDirection.back
          : CameraLensDirection.front;
      
      // Find camera with next direction
      final targetCameras = _cameras!
          .where((camera) => camera.lensDirection == nextDirection)
          .toList();
      
      if (targetCameras.isEmpty) {
        debugPrint('⚠️ No camera found with direction: $nextDirection');
        return;
      }
      
      final selectedCamera = targetCameras.first;
      
      // Create new controller
      final newController = CameraController(
        selectedCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );
      
      await newController.initialize();
      
      // Dispose old controller
      await _controller?.dispose();
      
      // Update state
      _controller = newController;
      _currentLensDirection = nextDirection;
      
      // Restore flash if it was on
      if (_isFlashOn) {
        await _controller!.setFlashMode(FlashMode.torch);
      }
      
      debugPrint('✅ Camera switched to: ${selectedCamera.name} (${selectedCamera.lensDirection})');
    } catch (e) {
      debugPrint('❌ Error switching camera: $e');
      rethrow;
    }
  }

  Future<void> dispose() async {
    if (_controller != null) {
      await _controller!.dispose();
      _controller = null;
    }
  }

  // Take picture with higher quality
  Future<String?> takePicture({int quality = 95}) async {
    if (_controller == null || !_controller!.value.isInitialized) {
      debugPrint('❌ Camera not ready');
      return null;
    }

    try {
      // Take picture
      final XFile picture = await _controller!.takePicture();
      debugPrint('📸 Picture taken: ${picture.path}');
      
      // Read bytes
      final bytes = await picture.readAsBytes();
      debugPrint('📸 Original image size: ${bytes.length} bytes');
      
      // Better compression - less aggressive
      Uint8List finalBytes = bytes;
      
      // Only compress if image is very large (over 2MB)
      if (bytes.length > 2000000) {
        debugPrint('📸 Compressing large image...');
        final compressed = await FlutterImageCompress.compressWithList(
          bytes,
          minWidth: 1200,
          minHeight: 1200,
          quality: quality,
          format: CompressFormat.jpeg,
        );
        finalBytes = compressed;
      }
      
      debugPrint('📸 Final image size: ${finalBytes.length} bytes');
      
      // Encode to base64
      final base64String = base64Encode(finalBytes);
      
      // Return with data URL prefix (server expects this format)
      final fullBase64 = 'data:image/jpeg;base64,$base64String';
      debugPrint('✅ Picture taken successfully (${fullBase64.length} chars)');
      
      return fullBase64;
      
    } catch (e) {
      debugPrint('❌ Error taking picture: $e');
      return null;
    }
  }

  // Toggle flash
  Future<void> toggleFlash(bool on) async {
    try {
      _isFlashOn = on;
      if (_controller != null && _controller!.value.isInitialized) {
        await _controller!.setFlashMode(
          on ? FlashMode.torch : FlashMode.off,
        );
        debugPrint('✅ Flash ${on ? 'ON' : 'OFF'}');
      }
    } catch (e) {
      debugPrint('❌ Flash toggle error: $e');
    }
  }

  Future<XFile?> pickImageFromGallery() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 85,
      );
      return pickedFile;
    } catch (e) {
      debugPrint('❌ Error picking image: $e');
      return null;
    }
  }

  Future<bool> detectFace(XFile imageFile) async {
    // In production, use ML Kit for face detection
    // For now, return true as mock
    return true;
  }

  Future<String?> compressExistingImage(String imagePath) async {
    try {
      final imageFile = File(imagePath);
      final bytes = await imageFile.readAsBytes();
      
      final compressed = await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: 1200,
        minHeight: 1200,
        quality: 85,
        format: CompressFormat.jpeg,
      );
      
      final base64String = base64Encode(compressed);
      return 'data:image/jpeg;base64,$base64String';
      
    } catch (e) {
      debugPrint('❌ Error compressing image: $e');
      return null;
    }
  }

  Future<double> getImageSize(String imagePath) async {
    try {
      final imageFile = File(imagePath);
      final bytes = await imageFile.readAsBytes();
      return bytes.length / 1024;
    } catch (e) {
      debugPrint('❌ Error getting image size: $e');
      return 0;
    }
  }
}