// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app/di/injector.dart';
import 'app/router/app_router.dart';  // ✅ IMPORT THIS
import 'core/config/env.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/dashboard/presentation/providers/dashboard_provider.dart';
import 'features/leave/presentation/providers/leave_provider.dart';
import 'features/company/presentation/providers/company_provider.dart';
import 'features/bluetooth/presentation/providers/bluetooth_provider.dart';
import '../../features/attendance/presentation/providers/attendance_provider.dart';
// ✅ ADD THIS IMPORT


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Env.init();
  await initInjector();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ CREATE ROUTER
    final appRouter = AppRouter();
    
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => getIt<AuthProvider>()),
        ChangeNotifierProvider<AttendanceProvider>(create: (_) => getIt<AttendanceProvider>()),
        ChangeNotifierProvider<DashboardProvider>(create: (_) => getIt<DashboardProvider>()),
        ChangeNotifierProvider<LeaveProvider>(create: (_) => getIt<LeaveProvider>()),
        ChangeNotifierProvider<CompanyProvider>(create: (_) => getIt<CompanyProvider>()),
        ChangeNotifierProvider<BluetoothProvider>(create: (_) => getIt<BluetoothProvider>()),
      ],
      child: MaterialApp.router(  // ✅ USE MaterialApp.router
        title: 'Attendance App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        debugShowCheckedModeBanner: false,
        routerConfig: appRouter.router,  // ✅ USE routerConfig
      ),
    );
  }
}