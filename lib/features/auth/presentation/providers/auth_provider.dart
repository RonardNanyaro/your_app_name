// lib/features/auth/presentation/providers/auth_provider.dart
import 'package:flutter/material.dart';
import 'package:your_app_name/features/auth/domain/repositories/auth_repository.dart';
import 'package:your_app_name/features/auth/domain/entities/user.dart';
import 'package:your_app_name/core/network/api_client.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;
  final ApiClient _apiClient;
  
  bool _isLoading = false;
  User? _currentUser;
  String? _error;
  bool _isLoadingProfile = false;

  AuthProvider(this._authRepository, this._apiClient);

  bool get isLoading => _isLoading;
  User? get currentUser => _currentUser;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  Future<Map<String, dynamic>> login(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final result = await _authRepository.login(email, password);
      
      debugPrint('📥 Login response: $result');

      if (result['success'] == true) {
        String? accessToken;
        String? refreshToken;
        
        if (result['access_token'] != null) {
          accessToken = result['access_token'] as String?;
          refreshToken = result['refresh_token'] as String?;
        } else if (result['data'] != null && result['data'] is Map<String, dynamic>) {
          final data = result['data'] as Map<String, dynamic>;
          accessToken = data['access_token'] as String?;
          refreshToken = data['refresh_token'] as String?;
        } else if (result['tokens'] != null && result['tokens'] is Map<String, dynamic>) {
          final tokens = result['tokens'] as Map<String, dynamic>;
          accessToken = tokens['access_token'] as String?;
          refreshToken = tokens['refresh_token'] as String?;
        }
        
        if (accessToken != null && refreshToken != null) {
          await _apiClient.storeTokens(accessToken, refreshToken);
          debugPrint('✅ Tokens stored successfully');
        } else {
          debugPrint('⚠️ No tokens found in response. Response keys: ${result.keys}');
        }
        
        await _loadCurrentUser();
        _setLoading(false);
        
        return {
          'success': true,
          'data': result['data'] ?? result,
        };
      } else {
        final errorMsg = result['error'] ?? result['message'] ?? 'Login failed';
        _setError(errorMsg);
        _setLoading(false);
        return {
          'success': false,
          'error': errorMsg,
        };
      }
    } catch (e) {
      debugPrint('❌ Login error: $e');
      _setError(e.toString());
      _setLoading(false);
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required int companyId,
    int? departmentId,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final result = await _authRepository.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
        companyId: companyId,
        departmentId: departmentId,
      );
      
      _setLoading(false);
      
      if (result['success'] == true) {
        if (result['access_token'] != null && result['refresh_token'] != null) {
          await _apiClient.storeTokens(
            result['access_token'],
            result['refresh_token'],
          );
          await _loadCurrentUser();
        }
        return {'success': true};
      }
      
      return result;
    } catch (e) {
      _setLoading(false);
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> forgotPassword(String emailOrPhone) async {
    _setLoading(true);
    _clearError();
    final result = await _authRepository.forgotPassword(emailOrPhone);
    _setLoading(false);
    return result;
  }

  Future<Map<String, dynamic>> resetPassword(String token, String newPassword) async {
    _setLoading(true);
    _clearError();
    final result = await _authRepository.resetPassword(token, newPassword);
    _setLoading(false);
    return result;
  }

  Future<void> _loadCurrentUser() async {
    // ✅ Prevent duplicate calls
    if (_isLoadingProfile) return;
    
    // ✅ Check if actually logged in first
    final isLoggedIn = await _authRepository.isLoggedIn();
    if (!isLoggedIn) {
      debugPrint('⚠️ Not logged in, skipping profile load');
      _currentUser = null;
      _isLoadingProfile = false;
      notifyListeners();
      return;
    }
    
    _isLoadingProfile = true;
    
    try {
      final user = await _authRepository.getCurrentUser();
      if (user != null) {
        _currentUser = user;
        debugPrint('✅ User loaded: ${_currentUser!.name} (ID: ${_currentUser!.id})');
        notifyListeners();
      } else {
        debugPrint('⚠️ User not found, checking auth status...');
        final isLoggedInAgain = await _authRepository.isLoggedIn();
        if (!isLoggedInAgain) {
          await logout();
        }
      }
    } catch (e) {
      debugPrint('❌ Error loading user: $e');
      // Don't logout on error, might just be network issue
    } finally {
      _isLoadingProfile = false;
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    await _apiClient.clearTokens();
    _currentUser = null;
    _error = null;
    _isLoading = false;
    _isLoadingProfile = false;
    notifyListeners();
    debugPrint('✅ Logged out');
  }

  // ✅ FIXED: Check auth status without auto-loading profile
  Future<bool> checkAuthStatus() async {
    // ✅ First check if there's a token
    final isLoggedIn = await _authRepository.isLoggedIn();
    
    debugPrint('🔍 checkAuthStatus: isLoggedIn = $isLoggedIn');
    
    if (!isLoggedIn) {
      debugPrint('⚠️ No token found. User is not authenticated.');
      _currentUser = null;
      _isLoading = false;
      notifyListeners();
      return false;
    }
    
    // ✅ Only load profile if user is actually logged in
    if (isLoggedIn && _currentUser == null) {
      debugPrint('✅ Token found, loading user profile...');
      await _loadCurrentUser();
    }
    
    return isLoggedIn && _currentUser != null;
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    if (error != null) notifyListeners();
  }

  void _clearError() {
    _error = null;
  }
}