import 'package:flutter/material.dart';
import 'router/app_router.dart';
import '../core/services/notification_helper.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _appRouter = AppRouter();

  @override
  void initState() {
    super.initState();
    
    // Initialize notifications
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationHelper.initialize();
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Attendance App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      routerConfig: _appRouter.router,
      debugShowCheckedModeBanner: false,
    );
  }
}