// lib/app/di/injector.dart
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/network/api_client.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/offline_sync_service.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/company/presentation/providers/company_provider.dart';
import '../../features/dashboard/presentation/providers/dashboard_provider.dart';
import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/repositories/dashboard_repository.dart';
import '../../features/dashboard/data/datasources/dashboard_remote_datasource.dart';

// ✅ Attendance imports
import '../../features/attendance/presentation/providers/attendance_provider.dart';
import '../../features/attendance/data/datasources/attendance_remote_datasource.dart';
import '../../features/attendance/data/repositories/attendance_repository_impl.dart';
import '../../features/attendance/domain/repositories/attendance_repository.dart';

// ✅ Leave imports
import '../../features/leave/presentation/providers/leave_provider.dart';
import '../../features/leave/data/datasources/leave_remote_datasource.dart';
import '../../features/leave/data/repositories/leave_repository_impl.dart';
import '../../features/leave/domain/repositories/leave_repository.dart';

// ✅ Bluetooth imports (Use alias to avoid conflict)
import '../../features/bluetooth/presentation/providers/bluetooth_provider.dart' as bluetooth;
import '../../features/bluetooth/data/datasources/bluetooth_datasource.dart';
import '../../features/bluetooth/data/repositories/bluetooth_repository_impl.dart';
import '../../features/bluetooth/domain/repositories/bluetooth_repository.dart';

final getIt = GetIt.instance;

Future<void> initInjector() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  getIt.registerLazySingleton<FlutterSecureStorage>(() => const FlutterSecureStorage());
  getIt.registerLazySingleton<ApiClient>(() => ApiClient());
  getIt.registerLazySingleton<AuthService>(() => AuthService(getIt<ApiClient>()));

  // Auth
  getIt.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSource(getIt<ApiClient>()));
  getIt.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(getIt<AuthRemoteDataSource>()));
  getIt.registerFactory<AuthProvider>(
    () => AuthProvider(
      getIt<AuthRepository>(),
      getIt<ApiClient>(),
    ),
  );

  // Company
  getIt.registerFactory<CompanyProvider>(() => CompanyProvider());

  // Dashboard
  getIt.registerLazySingleton<DashboardRemoteDataSource>(
    () => DashboardRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(getIt<DashboardRemoteDataSource>()),
  );
  getIt.registerFactory<DashboardProvider>(
    () => DashboardProvider(getIt<DashboardRepository>()),
  );

  // Attendance
  getIt.registerLazySingleton<AttendanceRemoteDataSource>(
    () => AttendanceRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<AttendanceRepository>(
    () => AttendanceRepositoryImpl(getIt<AttendanceRemoteDataSource>()),
  );
  getIt.registerFactory<AttendanceProvider>(
    () => AttendanceProvider(getIt<AttendanceRepository>()),
  );

  // Leave
  getIt.registerLazySingleton<LeaveRemoteDataSource>(
    () => LeaveRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<LeaveRepository>(
    () => LeaveRepositoryImpl(getIt<LeaveRemoteDataSource>()),
  );
  getIt.registerFactory<LeaveProvider>(
    () => LeaveProvider(getIt<LeaveRepository>()),
  );

  // ==================== BLUETOOTH (FIXED with alias) ====================
  // Data Source
  getIt.registerLazySingleton<BluetoothDataSource>(
    () => BluetoothDataSource(),
  );
  
  // Repository
  getIt.registerLazySingleton<BluetoothRepository>(
    () => BluetoothRepositoryImpl(getIt<BluetoothDataSource>()),
  );
  
  // Provider with ALL dependencies (using bluetooth alias)
  getIt.registerFactory<bluetooth.BluetoothProvider>(
    () => bluetooth.BluetoothProvider(
      getIt<BluetoothDataSource>(),
      getIt<AttendanceProvider>(),
      getIt<BluetoothRepository>(),
    ),
  );

  // Offline Sync
  getIt.registerLazySingleton<OfflineSyncService>(
    () => OfflineSyncService(
      attendanceDataSource: getIt<AttendanceRemoteDataSource>(),
      leaveDataSource: getIt<LeaveRemoteDataSource>(),
    ),
  );
}