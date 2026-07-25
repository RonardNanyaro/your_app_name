import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/env.dart';

class ApiClient {
  late Dio _dio;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  
  static const List<String> _publicEndpoints = [
    '/employee/login/',
    '/employee/register/',
    '/employee/forgot-password/',
    '/employee/reset-password/',
    '/companies/',
    '/health/',
  ];
  
  ApiClient() {
    // ✅ FIX: Increased timeout values
    _dio = Dio(BaseOptions(
      baseUrl: Env.baseUrl,
      connectTimeout: const Duration(seconds: 120),   
      receiveTimeout: const Duration(seconds: 120),   
      sendTimeout: const Duration(seconds: 60),       
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));
    
    _addInterceptors();
  }
  
  void _addInterceptors() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Check if this is a public endpoint
        final isPublic = _publicEndpoints.any((endpoint) => 
          options.path.contains(endpoint)
        );
        
        if (!isPublic) {
          final token = await _secureStorage.read(key: 'access_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
            debugPrint('🔐 Token added to request: ${options.path}');
          } else {
            debugPrint('⚠️ No token found for request: ${options.path}');
          }
        } else {
          debugPrint('🌐 Public endpoint (no token): ${options.path}');
        }
        
        final fullUrl = '${options.baseUrl}${options.path}';
        debugPrint('📤 ${options.method} $fullUrl');
        debugPrint('⏰ Timeout: ${options.sendTimeout}');
        
        return handler.next(options);
      },
      onResponse: (response, handler) {
        debugPrint('📥 Response: ${response.statusCode} ${response.requestOptions.path}');
        
        if (response.data != null) {
          final dataStr = response.data.toString();
          if (dataStr.length > 500) {
            debugPrint('📦 Response body: ${dataStr.substring(0, 500)}...');
          } else {
            debugPrint('📦 Response body: $dataStr');
          }
        } else {
          debugPrint('⚠️ Response body is null or empty');
        }
        
        return handler.next(response);
      },
      onError: (error, handler) async {
        debugPrint('❌ Error: ${error.response?.statusCode} ${error.requestOptions.path}');
        
        if (error.response?.data != null) {
          debugPrint('❌ Error data: ${error.response?.data}');
        } else {
          debugPrint('❌ Error message: ${error.message}');
        }
        
        // If token expired (401), try to refresh
        if (error.response?.statusCode == 401) {
          final refreshed = await _refreshToken();
          if (refreshed) {
            final newToken = await _secureStorage.read(key: 'access_token');
            error.requestOptions.headers['Authorization'] = 'Bearer $newToken';
            final response = await _dio.fetch(error.requestOptions);
            return handler.resolve(response);
          }
        }
        return handler.next(error);
      },
    ));
  }
  
  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _secureStorage.read(key: 'refresh_token');
      if (refreshToken == null || refreshToken.isEmpty) return false;
      
      final response = await _dio.post(
        '/token/refresh/',
        data: {'refresh': refreshToken},
      );
      
      if (response.statusCode == 200 && response.data != null && response.data['access'] != null) {
        await _secureStorage.write(key: 'access_token', value: response.data['access']);
        debugPrint('✅ Token refreshed successfully');
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('❌ Refresh token failed: $e');
      return false;
    }
  }
  
  Future<Map<String, dynamic>> post(String path, {dynamic data}) async {
    try {
      debugPrint('📤 POST $path');
      if (data != null) {
        final dataStr = data.toString();
        if (dataStr.length > 500) {
          debugPrint('📤 Request data: ${dataStr.substring(0, 500)}...');
        } else {
          debugPrint('📤 Request data: $dataStr');
        }
      }
      
      final response = await _dio.post(path, data: data);
      
      if (response.data == null) {
        debugPrint('⚠️ POST $path returned null response');
        return {
          'success': false,
          'error': 'Empty response from server',
        };
      }
      
      if (response.data is Map) {
        return response.data as Map<String, dynamic>;
      } else {
        return {
          'success': true,
          'data': response.data,
        };
      }
      
    } on DioException catch (e) {
      debugPrint('❌ POST $path error: ${e.message}');
      throw _handleError(e);
    } catch (e) {
      debugPrint('❌ POST $path unexpected error: $e');
      return {
        'success': false,
        'error': 'Unexpected error: $e',
      };
    }
  }
  
  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? queryParams}) async {
    try {
      debugPrint('📤 GET $path');
      if (queryParams != null) {
        debugPrint('📤 Query params: $queryParams');
      }
      
      final response = await _dio.get(path, queryParameters: queryParams);
      
      if (response.data == null) {
        debugPrint('⚠️ GET $path returned null response');
        return {
          'success': false,
          'error': 'Empty response from server',
        };
      }
      
      if (response.data is Map) {
        return response.data as Map<String, dynamic>;
      } else if (response.data is List) {
        return {
          'success': true,
          'data': response.data,
        };
      } else {
        return {
          'success': true,
          'data': response.data,
        };
      }
      
    } on DioException catch (e) {
      debugPrint('❌ GET $path error: ${e.message}');
      throw _handleError(e);
    } catch (e) {
      debugPrint('❌ GET $path unexpected error: $e');
      return {
        'success': false,
        'error': 'Unexpected error: $e',
      };
    }
  }
  
  Future<Map<String, dynamic>> put(String path, {dynamic data}) async {
    try {
      final response = await _dio.put(path, data: data);
      
      if (response.data == null) {
        return {
          'success': false,
          'error': 'Empty response from server',
        };
      }
      
      if (response.data is Map) {
        return response.data as Map<String, dynamic>;
      }
      
      return {
        'success': true,
        'data': response.data,
      };
      
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
  
  Future<Map<String, dynamic>> delete(String path) async {
    try {
      final response = await _dio.delete(path);
      
      if (response.data == null) {
        return {
          'success': false,
          'error': 'Empty response from server',
        };
      }
      
      if (response.data is Map) {
        return response.data as Map<String, dynamic>;
      }
      
      return {
        'success': true,
        'data': response.data,
      };
      
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
  
  String _handleError(DioException error) {
    if (error.response != null) {
      final data = error.response!.data;
      
      if (data == null) {
        return 'Server error: ${error.response?.statusCode}';
      }
      
      if (data is Map) {
        if (data.containsKey('error')) return data['error'].toString();
        if (data.containsKey('message')) return data['message'].toString();
        if (data.containsKey('detail')) return data['detail'].toString();
        if (data.containsKey('non_field_errors')) {
          final errors = data['non_field_errors'];
          if (errors is List) {
            return errors.join(', ');
          }
        }
        if (data.containsKey('errors')) {
          final errors = data['errors'];
          if (errors is Map) {
            return errors.values.map((e) => e.toString()).join(', ');
          }
        }
      }
      
      if (data is String) {
        return data;
      }
      
      return 'Server error: ${error.response?.statusCode}';
      
    } else if (error.type == DioExceptionType.connectionTimeout) {
      return 'Connection timeout. Please check your internet connection.';
    } else if (error.type == DioExceptionType.receiveTimeout) {
      return 'Server response timeout. Please try again.';
    } else if (error.type == DioExceptionType.connectionError) {
      return 'No internet connection. Please check your network.';
    } else if (error.type == DioExceptionType.cancel) {
      return 'Request was cancelled.';
    } else {
      return 'Something went wrong: ${error.message}';
    }
  }
  
  Future<void> storeTokens(String accessToken, String refreshToken) async {
    await _secureStorage.write(key: 'access_token', value: accessToken);
    await _secureStorage.write(key: 'refresh_token', value: refreshToken);
    debugPrint('✅ Tokens stored successfully');
  }
  
  Future<void> clearTokens() async {
    await _secureStorage.delete(key: 'access_token');
    await _secureStorage.delete(key: 'refresh_token');
    debugPrint('✅ Tokens cleared');
  }
  
  Future<bool> isLoggedIn() async {
    final token = await _secureStorage.read(key: 'access_token');
    return token != null && token.isNotEmpty;
  }
  
  Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: 'access_token');
  }
}