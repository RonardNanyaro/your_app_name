import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

class ImageCompressionService {
  // Target size in KB
  static const int targetSizeKB = 150;
  static const int maxWidth = 800;
  static const int maxHeight = 800;
  static const int initialQuality = 85;
  static const int minQuality = 40;
  
  /// Compress image from File
  static Future<Uint8List> compressImage(File imageFile, {int? targetQuality}) async {
    try {
      // Read original image
      final originalBytes = await imageFile.readAsBytes();
      
      // Get original size
      final originalSizeKB = originalBytes.length / 1024;
      debugPrint('Original image size: ${originalSizeKB.toStringAsFixed(2)} KB');
      
      // Determine starting quality
      int quality = targetQuality ?? initialQuality;
      
      // Try to compress - store as non-nullable with fallback
      Uint8List compressedBytes = await FlutterImageCompress.compressWithFile(
        imageFile.absolute.path,
        minWidth: maxWidth,
        minHeight: maxHeight,
        quality: quality,
      ) ?? originalBytes;
      
      // Check if we need more compression
      int attempt = 0;
      int maxAttempts = 5;
      
      while (compressedBytes.length / 1024 > targetSizeKB && 
             attempt < maxAttempts && 
             quality > minQuality) {
        quality -= 10;
        final compressed = await FlutterImageCompress.compressWithFile(
          imageFile.absolute.path,
          minWidth: maxWidth - (attempt * 100),
          minHeight: maxHeight - (attempt * 100),
          quality: quality,
        );
        if (compressed != null) {
          compressedBytes = compressed;
        }
        attempt++;
      }
      
      final compressedSizeKB = compressedBytes.length / 1024;
      debugPrint('Compressed image size: ${compressedSizeKB.toStringAsFixed(2)} KB (${(compressedSizeKB / originalSizeKB * 100).toStringAsFixed(0)}% of original)');
      
      return compressedBytes;
    } catch (e) {
      debugPrint('Image compression error: $e');
      return await imageFile.readAsBytes();
    }
  }
  
  /// Compress from bytes
  static Future<Uint8List> compressBytes(Uint8List bytes, {int targetQuality = 70}) async {
    try {
      final result = await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: maxWidth,
        minHeight: maxHeight,
        quality: targetQuality,
      );
      // ignore: dead_null_aware_expression
      return result ?? bytes;
    } catch (e) {
      debugPrint('Bytes compression error: $e');
      return bytes;
    }
  }
  
  /// Compress and convert to base64
  static Future<String> compressAndEncode(File imageFile) async {
    final compressedBytes = await compressImage(imageFile);
    final base64String = base64Encode(compressedBytes);
    return 'data:image/jpeg;base64,$base64String';
  }
  
  /// Get image size in KB
  static Future<double> getImageSizeKB(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    return bytes.length / 1024;
  }
  
  /// Resize image only (no quality loss)
  static Future<Uint8List> resizeImage(File imageFile, {int width = 800, int height = 800}) async {
    try {
      final result = await FlutterImageCompress.compressWithFile(
        imageFile.absolute.path,
        minWidth: width,
        minHeight: height,
        quality: 90,
      );
      return result ?? await imageFile.readAsBytes();
    } catch (e) {
      debugPrint('Resize error: $e');
      return await imageFile.readAsBytes();
    }
  }
}