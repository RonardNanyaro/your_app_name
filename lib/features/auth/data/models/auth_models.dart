class LoginRequest {
  final String email;
  final String password;

  LoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
  };
}

class LoginResponse {
  final bool success;
  final String? accessToken;
  final String? refreshToken;
  final Map<String, dynamic>? user;
  final String? error;

  LoginResponse({
    required this.success,
    this.accessToken,
    this.refreshToken,
    this.user,
    this.error,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json['success'] ?? false,
      accessToken: json['access_token'],
      refreshToken: json['refresh_token'],
      user: json['user'],
      error: json['error'],
    );
  }
}

class RegisterRequest {
  final String name;
  final String email;
  final String phone;
  final String password;
  final int companyId;
  final int? departmentId;

  RegisterRequest({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.companyId,
    this.departmentId,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'phone': phone,
    'password': password,
    'company_id': companyId,
    'department_id': departmentId,
  };
}