import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
class LeaveRemoteDataSource {
  final ApiClient _apiClient;
  LeaveRemoteDataSource(this._apiClient);
  Future<Map<String,dynamic>> getLeaves() async => await _apiClient.get(ApiEndpoints.leaveHistory);
  Future<Map<String,dynamic>> getLeaveBalance() async => await _apiClient.get(ApiEndpoints.leaveBalance);
  Future<Map<String,dynamic>> applyLeave(Map<String,dynamic> data) async => await _apiClient.post(ApiEndpoints.applyLeave, data: data);
  Future<Map<String,dynamic>> cancelLeave(int leaveId) async => await _apiClient.post('${ApiEndpoints.cancelLeave}$leaveId/');
}
