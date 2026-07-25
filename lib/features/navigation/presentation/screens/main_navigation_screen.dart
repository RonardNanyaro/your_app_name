// lib/features/navigation/presentation/screens/main_navigation_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../dashboard/presentation/screens/dashboard_screen.dart';
import '../../../attendance/presentation/screens/history_screen.dart';
import '../../../leave/presentation/screens/leave_screen.dart';
import '../../../bluetooth/presentation/screens/beacon_scan_screen.dart';
import '../../../../app/di/injector.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';
import '../../../leave/presentation/providers/leave_provider.dart';
import '/../features/attendance/presentation/providers/attendance_provider.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    BeaconScanScreen(),
    DashboardScreen(),
    HistoryScreen(),
    LeaveScreen(),
  ];

  final List<String> _titles = [
    'Beacon Scanner',
    'Dashboard',
    'Attendance History',
    'Leave Management',
  ];

  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _refreshTabData(index);
  }

  void _refreshTabData(int index) {
    switch (index) {
      case 1:
        try {
          final dashboardProvider = getIt<DashboardProvider>();
          final attendanceProvider = getIt<AttendanceProvider>();
          dashboardProvider.loadDashboardData();
          attendanceProvider.loadTodayStatus();
          attendanceProvider.getVerificationStatus();
        } catch (e) {
          debugPrint('Error loading dashboard data: $e');
        }
        break;
      case 2:
        try {
          final attendanceProvider = getIt<AttendanceProvider>();
          attendanceProvider.loadHistory(days: 30);
        } catch (e) {
          debugPrint('Error loading history data: $e');
        }
        break;
      case 3:
        try {
          final leaveProvider = getIt<LeaveProvider>();
          leaveProvider.loadAllData();
        } catch (e) {
          debugPrint('Error loading leave data: $e');
        }
        break;
    }
  }

  void _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      context.pushReplacement('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          _titles[_selectedIndex],
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.bluetooth_rounded, 'Beacon', 0),
              _buildNavItem(Icons.analytics_rounded, 'Stats', 1),
              _buildNavItem(Icons.history_rounded, 'History', 2),
              _buildNavItem(Icons.flight_takeoff_rounded, 'Leave', 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => _onTabSelected(index),
        splashColor: Colors.blue.withAlpha(50),
        highlightColor: Colors.blue.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.blue.shade700 : Colors.grey.shade600,
                size: 28,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected ? Colors.blue.shade700 : Colors.grey.shade600,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              if (isSelected)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  height: 3,
                  width: 24,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade700,
                    borderRadius: BorderRadius.circular(2),
                  ),
                )
              else
                const SizedBox(height: 7),
            ],
          ),
        ),
      ),
    );
  }
}