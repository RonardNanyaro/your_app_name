import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';

class AuthRemoteDataSource {
  final ApiClient _apiClient;

  AuthRemoteDataSource(this._apiClient);

  //  STORE TOKENS - Add this method!
  Future<void> storeTokens(String accessToken, String refreshToken) async {
    await _apiClient.storeTokens(accessToken, refreshToken);
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    return await _apiClient.post(
      ApiEndpoints.employeeLogin,
      data: {'email': email, 'password': password},
    );
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    return await _apiClient.post(
      ApiEndpoints.employeeRegister,
      data: data,
    );
  }

  Future<Map<String, dynamic>> forgotPassword(String emailOrPhone) async {
    return await _apiClient.post(
      ApiEndpoints.employeeForgotPassword,
      data: {'email_or_phone': emailOrPhone},
    );
  }

  Future<Map<String, dynamic>> resetPassword(String token, String newPassword) async {
    return await _apiClient.post(
      ApiEndpoints.employeeResetPassword,
      data: {'token': token, 'new_password': newPassword},
    );
  }

  Future<Map<String, dynamic>> getProfile() async {
    return await _apiClient.get(ApiEndpoints.employeeProfile);
  }

  Future<void> logout() async {
    await _apiClient.clearTokens();
  }

  Future<bool> isLoggedIn() async {
    return await _apiClient.isLoggedIn();
  }
}
