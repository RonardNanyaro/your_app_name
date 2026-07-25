// lib/features/dashboard/data/datasources/dashboard_remote_datasource.dart
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';

class DashboardRemoteDataSource {
  final ApiClient _apiClient;

  DashboardRemoteDataSource(this._apiClient);

  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      return await _apiClient.get(ApiEndpoints.dashboardStats);
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }
}
