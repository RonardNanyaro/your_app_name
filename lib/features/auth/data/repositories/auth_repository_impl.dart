import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepositoryImpl(this._remoteDataSource);

  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _remoteDataSource.login(email, password);
      
      //  Return the full response including tokens
      return response;
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  @override
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required int companyId,
    int? departmentId,
  }) async {
    try {
      final response = await _remoteDataSource.register({
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'company_id': companyId,
        'department_id': departmentId,
      });
      return response;
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  @override
  Future<Map<String, dynamic>> forgotPassword(String emailOrPhone) async {
    try {
      return await _remoteDataSource.forgotPassword(emailOrPhone);
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  @override
  Future<Map<String, dynamic>> resetPassword(String token, String newPassword) async {
    try {
      return await _remoteDataSource.resetPassword(token, newPassword);
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  @override
  Future<Map<String, dynamic>> getProfile() async {
    try {
      return await _remoteDataSource.getProfile();
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  @override
  Future<void> logout() async {
    await _remoteDataSource.logout();
  }

  @override
  Future<bool> isLoggedIn() async {
    return await _remoteDataSource.isLoggedIn();
  }

  @override
  Future<User?> getCurrentUser() async {
    final response = await getProfile();
    if (response['success'] && response['profile'] != null) {
      return User.fromJson(response['profile']);
    }
    return null;
  }
}
