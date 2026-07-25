import '../entities/user.dart';

abstract class AuthRepository {
  Future<Map<String, dynamic>> login(String email, String password);
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required int companyId,
    int? departmentId,
  });
  Future<Map<String, dynamic>> forgotPassword(String emailOrPhone);
  Future<Map<String, dynamic>> resetPassword(String token, String newPassword);
  Future<Map<String, dynamic>> getProfile();
  Future<void> logout();
  Future<bool> isLoggedIn();
  Future<User?> getCurrentUser();
}
