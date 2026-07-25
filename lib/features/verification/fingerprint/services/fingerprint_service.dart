// lib/features/verification/fingerprint/services/fingerprint_service.dart
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class FingerprintService {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  
  static const String _fingerprintHashKey = 'stored_fingerprint_hash';
  static const String _deviceIdKey = 'device_id';

  Future<bool> isBiometricAvailable() async {
    try {
      final isAvailable = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      return isAvailable && isDeviceSupported;
    } catch (e) {
      debugPrint('Biometric availability error: $e');
      return false;
    }
  }

  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      debugPrint('Get biometrics error: $e');
      return [];
    }
  }

  Future<bool> authenticate({
    required String reason,
    bool stickyAuth = true,
    bool biometricOnly = true,
  }) async {
    try {
      final isAvailable = await isBiometricAvailable();
      if (!isAvailable) {
        debugPrint('❌ Biometrics not available');
        return false;
      }

      return await _localAuth.authenticate(
        localizedReason: reason,
        options: AuthenticationOptions(
          stickyAuth: stickyAuth,
          biometricOnly: biometricOnly,
          useErrorDialogs: true,
          sensitiveTransaction: true,
        ),
      );
    } catch (e) {
      debugPrint('Authentication error: $e');
      return false;
    }
  }

  // ✅ FIX: Generate consistent fingerprint hash
  Future<String> generateFingerprintHash() async {
    try {
      // Get or create consistent device ID
      String deviceId = await _getOrCreateDeviceId();
      
      // Get user ID
      String userId = await _getUserId();
      
      // Create consistent hash
      final combined = 'fingerprint_$deviceId$userId';
      final bytes = utf8.encode(combined);
      final digest = sha256.convert(bytes);
      final hash = digest.toString();
      
      debugPrint('✅ Generated consistent fingerprint hash (length: ${hash.length})');
      return hash;
    } catch (e) {
      debugPrint('❌ Error generating fingerprint hash: $e');
      // Fallback
      final deviceId = await _getOrCreateDeviceId();
      final bytes = utf8.encode('fingerprint_fallback_$deviceId');
      final digest = sha256.convert(bytes);
      return digest.toString();
    }
  }

  Future<String> _getOrCreateDeviceId() async {
    try {
      String? deviceId = await _secureStorage.read(key: _deviceIdKey);
      if (deviceId == null || deviceId.isEmpty) {
        deviceId = _generateDeviceId();
        await _secureStorage.write(key: _deviceIdKey, value: deviceId);
        debugPrint('✅ Created new device ID: $deviceId');
      }
      return deviceId;
    } catch (e) {
      debugPrint('❌ Error getting device ID: $e');
      return 'default_device_001';
    }
  }

  String _generateDeviceId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final random = timestamp.substring(timestamp.length - 8);
    return 'device_$random';
  }

  Future<String> _getUserId() async {
    try {
      final userId = await _secureStorage.read(key: 'user_id');
      return userId ?? 'default_user';
    } catch (e) {
      return 'default_user';
    }
  }

  Future<void> storeFingerprintHash(String hash) async {
    try {
      await _secureStorage.write(key: _fingerprintHashKey, value: hash);
      debugPrint('✅ Fingerprint hash stored successfully');
    } catch (e) {
      debugPrint('❌ Error storing fingerprint hash: $e');
    }
  }

  Future<String?> getStoredFingerprintHash() async {
    try {
      return await _secureStorage.read(key: _fingerprintHashKey);
    } catch (e) {
      debugPrint('❌ Error getting stored fingerprint hash: $e');
      return null;
    }
  }

  Future<bool> verifyFingerprint(String providedHash) async {
    try {
      final storedHash = await getStoredFingerprintHash();
      if (storedHash == null) {
        debugPrint('❌ No stored fingerprint hash found');
        return false;
      }
      
      final isMatch = providedHash == storedHash;
      debugPrint('🔍 Fingerprint verification: ${isMatch ? '✅ MATCH' : '❌ NO MATCH'}');
      return isMatch;
    } catch (e) {
      debugPrint('❌ Error verifying fingerprint: $e');
      return false;
    }
  }

  String getBiometricTypeName(BiometricType type) {
    switch (type) {
      case BiometricType.face:
        return 'Face ID';
      case BiometricType.fingerprint:
        return 'Fingerprint';
      case BiometricType.iris:
        return 'Iris Scan';
      case BiometricType.strong:
        return 'Strong Biometric';
      default:
        return 'Biometric';
    }
  }

  Future<void> clearStoredFingerprint() async {
    try {
      await _secureStorage.delete(key: _fingerprintHashKey);
      debugPrint('✅ Fingerprint hash cleared');
    } catch (e) {
      debugPrint('❌ Error clearing fingerprint hash: $e');
    }
  }
}