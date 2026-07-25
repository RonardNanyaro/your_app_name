import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class CameraService {
  CameraController? _controller;
  List<CameraDescription>? _cameras;

  Future<void> initialize() async {
    if (kIsWeb) {
      debugPrint('📷 Camera not available on Web');
      return;
    }

    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        final frontCamera = _cameras!.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.front,
          orElse: () => _cameras!.first,
        );
        _controller = CameraController(
          frontCamera,
          ResolutionPreset.medium,
          enableAudio: false,
        );
        await _controller!.initialize();
        debugPrint('✅ Camera initialized');
      }
    } on PlatformException catch (e) {
      debugPrint('❌ Camera error: $e');
    }
  }

  CameraController? get controller => _controller;
  List<CameraDescription>? get cameras => _cameras;
  bool get isInitialized => _controller != null && _controller!.value.isInitialized;

  Future<void> dispose() async {
    if (_controller != null) {
      await _controller!.dispose();
    }
  }

  Future<String?> takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      return null;
    }

    try {
      final XFile picture = await _controller!.takePicture();
      return picture.path;
    } catch (e) {
      debugPrint('❌ Take picture error: $e');
      return null;
    }
  }

  Future<XFile?> pickImageFromGallery() async {
    try {
      final picker = ImagePicker();
      return await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        imageQuality: 70,
      );
    } catch (e) {
      return null;
    }
  }

  Future<bool> detectFace(XFile imageFile) async {
    return true;
  }

  void switchCamera() {
    if (_cameras == null || _cameras!.length < 2) return;
    
    final currentIndex = _cameras!.indexWhere(
      (camera) => camera.lensDirection == _controller!.description.lensDirection,
    );
    
    final nextIndex = (currentIndex + 1) % _cameras!.length;
    final newController = CameraController(
      _cameras![nextIndex],
      ResolutionPreset.medium,
      enableAudio: false,
    );
    
    _controller?.dispose();
    _controller = newController;
    _controller!.initialize();
  }
}
