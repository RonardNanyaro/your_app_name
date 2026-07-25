// lib/features/dashboard/domain/repositories/dashboard_repository.dart
import '../entities/dashboard_stats_entity.dart';

abstract class DashboardRepository {
  Future<DashboardStatsEntity> getDashboardStats();
}
