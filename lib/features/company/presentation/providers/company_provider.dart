import 'package:flutter/foundation.dart';
import 'package:your_app_name/core/services/company_service.dart';
import 'package:your_app_name/core/network/api_client.dart';

class CompanyProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _companies = [];
  List<Map<String, dynamic>> _departments = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Map<String, dynamic>> get companies => _companies;
  List<Map<String, dynamic>> get departments => _departments;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  final CompanyService _companyService = CompanyService(ApiClient());

  Future<void> loadCompanies() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _companyService.getCompanies();
      if (response['success'] == true) {
        _companies = List<Map<String, dynamic>>.from(response['companies']);
        debugPrint('✅ Loaded ${_companies.length} companies');
      } else {
        _errorMessage = 'Failed to load companies';
        _companies = [];
      }
    } catch (e) {
      _errorMessage = 'Error: $e';
      _companies = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadDepartments(int companyId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _companyService.getDepartments(companyId);
      if (response['success'] == true) {
        _departments = List<Map<String, dynamic>>.from(response['departments']);
        debugPrint('✅ Loaded ${_departments.length} departments');
      } else {
        _errorMessage = 'Failed to load departments';
        _departments = [];
      }
    } catch (e) {
      _errorMessage = 'Error: $e';
      _departments = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearDepartments() {
    _departments = [];
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
