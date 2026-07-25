class User {
  final int id;
  final String email;
  final String name;
  final String? department;
  final int? companyId;
  final String? companyName;
  final String? phone;
  final String status;

  User({
    required this.id,
    required this.email,
    required this.name,
    this.department,
    this.companyId,
    this.companyName,
    this.phone,
    required this.status,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      department: json['department'],
      companyId: json['company_id'],
      companyName: json['company_name'],
      phone: json['phone'],
      status: json['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'department': department,
      'company_id': companyId,
      'company_name': companyName,
      'phone': phone,
      'status': status,
    };
  }
}