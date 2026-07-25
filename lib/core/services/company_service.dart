import '../network/api_client.dart';
import '../network/api_endpoints.dart';

class CompanyService {
  final ApiClient _apiClient;

  CompanyService(this._apiClient);

  Future<Map<String, dynamic>> getCompanies() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.companies);
      return response;
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> getDepartments(int companyId) async {
    try {
      // ✅ FIXED: Added /departments/ to the URL
      final response = await _apiClient.get(
        '${ApiEndpoints.departmentsByCompany}/$companyId/departments/',
      );
      return response;
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }
}
