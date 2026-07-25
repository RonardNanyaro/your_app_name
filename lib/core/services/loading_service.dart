import 'package:flutter/material.dart';

class LoadingService {
  static OverlayEntry? _overlayEntry;
  static bool _isLoading = false;

  void showLoading(BuildContext context, {String? message}) {
    if (_isLoading) return;
    
    _isLoading = true;
    _overlayEntry = OverlayEntry(
      builder: (context) => _LoadingOverlay(message: message ?? 'Loading...'),
    );
    
    Overlay.of(context).insert(_overlayEntry!);
  }

  void hideLoading() {
    if (!_isLoading) return;
    
    _isLoading = false;
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  bool get isLoading => _isLoading;
}

class _LoadingOverlay extends StatelessWidget {
  final String message;
  
  const _LoadingOverlay({required this.message});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black54,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                message,
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}