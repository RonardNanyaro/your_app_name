import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  final SharedPreferences _sharedPreferences;
  final FlutterSecureStorage _secureStorage;

  StorageService(this._sharedPreferences, this._secureStorage);

  // Regular storage (non-sensitive data)
  Future<void> saveString(String key, String value) async {
    await _sharedPreferences.setString(key, value);
  }

  String? getString(String key) {
    return _sharedPreferences.getString(key);
  }

  Future<void> saveBool(String key, bool value) async {
    await _sharedPreferences.setBool(key, value);
  }

  bool? getBool(String key) {
    return _sharedPreferences.getBool(key);
  }

  Future<void> remove(String key) async {
    await _sharedPreferences.remove(key);
  }

  // Secure storage (sensitive data - tokens, passwords)
  Future<void> saveSecureString(String key, String value) async {
    await _secureStorage.write(key: key, value: value);
  }

  Future<String?> getSecureString(String key) async {
    return await _secureStorage.read(key: key);
  }

  Future<void> deleteSecureString(String key) async {
    await _secureStorage.delete(key: key);
  }

  Future<void> clearAll() async {
    await _sharedPreferences.clear();
    await _secureStorage.deleteAll();
  }

  // User session management
  Future<void> saveAuthToken(String token) async {
    await saveSecureString('auth_token', token);
  }

  Future<String?> getAuthToken() async {
    return await getSecureString('auth_token');
  }

  Future<void> saveUserEmail(String email) async {
    await saveString('user_email', email);
  }

  String? getUserEmail() {
    return getString('user_email');
  }

  Future<bool> isLoggedIn() async {
    final token = await getAuthToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    await deleteSecureString('auth_token');
    await remove('user_email');
  }

  // ==========================================
  // ✅ NEW METHODS FOR BEACON AND CHECK-IN
  // ==========================================

  // Auto check-in settings
  Future<bool?> getAutoCheckInEnabled() async {
    return getBool('auto_check_in_enabled');
  }

  Future<void> setAutoCheckInEnabled(bool enabled) async {
    await saveBool('auto_check_in_enabled', enabled);
  }

  // Fingerprint storage (stored securely)
  Future<String?> getStoredFingerprint() async {
    return await getSecureString('stored_fingerprint');
  }

  Future<void> setStoredFingerprint(String fingerprint) async {
    await saveSecureString('stored_fingerprint', fingerprint);
  }

  // Beacon storage
  Future<void> saveConfiguredBeacons(List<String> beacons) async {
    await saveString('configured_beacons', beacons.join(','));
  }

  List<String> getConfiguredBeacons() {
    final data = getString('configured_beacons');
    if (data != null && data.isNotEmpty) {
      return data.split(',').where((b) => b.isNotEmpty).toList();
    }
    return [];
  }

  // Offline check-in data
  Future<void> saveOfflineCheckIn(Map<String, dynamic> data) async {
    try {
      final existing = getString('offline_check_ins');
      List<dynamic> list = [];
      if (existing != null && existing.isNotEmpty) {
        list = List<dynamic>.from(jsonDecode(existing));
      }
      list.add(data);
      await saveString('offline_check_ins', jsonEncode(list));
    } catch (e) {
      print('Error saving offline check-in: $e');
    }
  }

  List<Map<String, dynamic>> getOfflineCheckIns() {
    try {
      final data = getString('offline_check_ins');
      if (data != null && data.isNotEmpty) {
        final List<dynamic> list = jsonDecode(data);
        return list.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      print('Error getting offline check-ins: $e');
    }
    return [];
  }

  Future<void> clearOfflineCheckIns() async {
    await remove('offline_check_ins');
  }

  // Last detected beacon
  Future<void> saveLastDetectedBeacon(String beaconId) async {
    await saveString('last_detected_beacon', beaconId);
  }

  String? getLastDetectedBeacon() {
    return getString('last_detected_beacon');
  }

  // User profile
  Future<void> saveUserProfile(Map<String, dynamic> profile) async {
    await saveString('user_profile', jsonEncode(profile));
  }

  Map<String, dynamic>? getUserProfile() {
    try {
      final data = getString('user_profile');
      if (data != null && data.isNotEmpty) {
        return jsonDecode(data) as Map<String, dynamic>;
      }
    } catch (e) {
      print('Error getting user profile: $e');
    }
    return null;
  }
}