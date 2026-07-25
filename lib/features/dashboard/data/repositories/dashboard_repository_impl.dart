// lib/features/dashboard/data/repositories/dashboard_repository_impl.dart
import '../../domain/repositories/dashboard_repository.dart';
import '../../domain/entities/dashboard_stats_entity.dart';
import '../datasources/dashboard_remote_datasource.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource _remoteDataSource;

  DashboardRepositoryImpl(this._remoteDataSource);

  @override
  Future<DashboardStatsEntity> getDashboardStats() async {
    try {
      final response = await _remoteDataSource.getDashboardStats();
      
      if (response['success'] == true) {
        return DashboardStatsEntity.fromJson(response);
      }
      
      return const DashboardStatsEntity();
    } catch (e) {
      return const DashboardStatsEntity();
    }
  }
}
