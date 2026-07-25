import 'package:flutter/material.dart';

class FaceDetectionOverlay extends StatelessWidget {
  final bool isDetecting;

  const FaceDetectionOverlay({
    super.key,
    this.isDetecting = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isDetecting ? Colors.green : Colors.white,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDetecting ? Colors.green : Colors.white).withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Container(
        width: 200,
        height: 200,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.transparent,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.face,
              size: 60,
              color: isDetecting ? Colors.green : Colors.white.withValues(alpha: 0.8),
            ),
            const SizedBox(height: 8),
            Text(
              isDetecting ? 'Face Detected' : 'Center Your Face',
              style: TextStyle(
                color: isDetecting ? Colors.green : Colors.white,
                fontWeight: FontWeight.bold,
                backgroundColor: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}