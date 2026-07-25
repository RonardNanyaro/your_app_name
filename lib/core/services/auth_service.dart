import '../network/api_client.dart';
import '../network/api_endpoints.dart';

class AuthService {
  final ApiClient _apiClient;

  AuthService(this._apiClient);

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.employeeLogin,
        data: {'email': email, 'password': password},
      );
      
      if (response['success'] == true) {
        // Store tokens
        await _apiClient.storeTokens(
          response['access_token'],
          response['refresh_token'],
        );
        return response;
      }
      return {'success': false, 'error': response['error'] ?? 'Login failed'};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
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
    try {
      final response = await _apiClient.post(
        ApiEndpoints.employeeRegister,
        data: {
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
          'company_id': companyId,
          'department_id': departmentId,
        },
      );
      return response;
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> forgotPassword(String emailOrPhone) async {
    try {
      return await _apiClient.post(
        ApiEndpoints.employeeForgotPassword,
        data: {'email_or_phone': emailOrPhone},
      );
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> resetPassword(String token, String newPassword) async {
    try {
      return await _apiClient.post(
        ApiEndpoints.employeeResetPassword,
        data: {'token': token, 'new_password': newPassword},
      );
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> getProfile() async {
    try {
      return await _apiClient.get(ApiEndpoints.employeeProfile);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<void> logout() async {
    await _apiClient.clearTokens();
  }

  Future<bool> isLoggedIn() async {
    return await _apiClient.isLoggedIn();
  }
}